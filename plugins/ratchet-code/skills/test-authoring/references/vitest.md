# Vitest

These rules add to the general ones in the skill.

## Every Vitest test

- Isolate tests with Vitest lifecycle hooks. Restore spies, environment variables, timers, and
  globals after each test, so one test cannot change another's module graph or process state.
- Pass the environment to the code under test as an argument where it accepts one, instead of
  assigning `process.env`. An assignment leaks into every other test in the worker.
- A project's `exclude` replaces Vitest's defaults. Spread `configDefaults.exclude`, or list the
  dependency and build directories again, or the run collects tests from installed packages.
- Prefer a deterministic async assertion to a timing wait. Await the promise, the event, or
  `vi.waitFor` on a condition; do not sleep.
- When the test waits for an event, bound the wait and name the event. Create the waiter before
  the action, so an event fired synchronously is not missed, and reject at a named deadline with
  an error that says which event never came. A bare `await once(emitter, 'ready')` or
  `new Promise((r) => emitter.once('x', r))` hangs until the shard times out and names nothing.
  The deadline only bounds a failure; the test still proceeds the moment the event fires. Set it
  shorter than the time the test has left (Vitest's default timeout is 5 seconds, counted from the
  start of the test, so a waiter created late has less), or the runner reports its generic timeout
  first and the event is not named. A test under `vi.useFakeTimers()` must
  advance the fake clock past the deadline when it expects the failure, or the deadline never fires.

  ```ts
  const EVENT_DEADLINE_MS = 1_000 // shorter than the test timeout

  function waitForEvent<T>(emitter: EventEmitter, name: string) {
    let cancel = () => {}
    const promise = new Promise<T>((resolve, reject) => {
      const onEvent = (value: T) => {
        clearTimeout(timer)
        resolve(value)
      }
      const timer = setTimeout(() => {
        emitter.off(name, onEvent) // leave no stale listener for the next test
        reject(new Error(`timed out after ${EVENT_DEADLINE_MS}ms waiting for "${name}"`))
      }, EVENT_DEADLINE_MS)
      cancel = () => {
        clearTimeout(timer)
        emitter.off(name, onEvent)
      }
      emitter.once(name, onEvent)
    })
    return { promise, cancel }
  }

  const ready = waitForEvent(worker, 'ready') // before the action
  try {
    worker.start() // a synchronous action; for an async one, see below
  } catch (error) {
    ready.cancel() // the action failed: do not let the timer reject after the real failure
    throw error
  }
  await ready.promise

  // An async action: await it with the waiter, and cancel the waiter if the action rejects, so the
  // test reports the action's error and not the event timeout.
  const ready2 = waitForEvent(worker, 'ready')
  try {
    await Promise.all([worker.startAsync(), ready2.promise])
  } catch (error) {
    ready2.cancel()
    throw error
  }
  ```

- Mock an external boundary: a provider, a transport, the clock, the environment. Do not mock the
  module under test, and avoid mocking application modules.
- When a module mock is necessary, keep its export shape: type the factory against the real
  module and spread the actual exports. Update a static factory when the mocked module gains an export.
- Use a typed factory for test data when the project supplies one.
- Create a temporary directory with `mkdtemp` under `os.tmpdir()` and remove it after the test,
  not a fixed path under the repository or the working directory.
- Run the selected file or project before the broader suite.

## Backend: persistence, providers, services, queues

- Exercise a real database, queue, or internal service when the test environment controls its
  lifecycle. Mock only the external provider edge. A mock-only test proves nothing about wiring,
  serialization, transactions, or retries.
- Give every fixture a collision-safe identity: a random or generated id, email, or key. A shared
  store is used by other tests at the same time, and a fixed value collides.
- Clean up only what the test created, by the ids it created. Never truncate a table or reset
  shared state that concurrent tests use.
- Assert only on rows the test owns. A test of a sweep passes its own ids and a small batch to the
  real processor, and checks that an equally eligible row outside those ids is unchanged;
  timestamps and page size alone do not make rows yours. An exact aggregate over shared rows needs
  a reserved window, released when the test ends. A helper's module-level state is per test, or
  append-only and keyed by test; a shared singleton with a reset lets one file wipe another's data.
- Never insert a row whose ordering key is an extreme value outside a helper that reserves the
  range and registers its cleanup. Extreme values include a terminal UUID such as
  `ffffffff-ffff-7fff-…`, a timestamp after the year 2200 or at the epoch, and an all-zero hash.
  A paged or ordered read reaches the extreme first, so the row belongs to every test that reads
  the table, and a leftover from a failed run breaks them all. A reserved window must not overlap
  any fixture that writes the table, and other tests' ordered reads of that table exclude it. A default in a shared helper counts: a helper that fills a
  hash with zeros puts every test's row at the extreme.
- Inject a write failure through the query layer the code already accepts, scoped to the one call,
  not with a trigger or other schema object: it locks tables other tests use and outlives a failed
  cleanup.
- A plan assertion (join order, index use) flakes in a shared database, because concurrent writers
  shift planner statistics. Run it in a suite with its own database and no concurrent writers.
- A table a plan gate reads stays within `ANALYZE`'s sample, 300 × `default_statistics_target`
  rows (30,000 at the default of 100), or the columns the gate depends on get a statistics target
  of at least the row count divided by 300 (`ALTER TABLE … ALTER COLUMN … SET STATISTICS`). The
  target stops at 10,000, so a table past 3,000,000 rows is too large for a stable gate: shrink
  the seed. Past the sample, `ANALYZE` reads a
  random subset, the estimates change from run to run, and the plan flips with them. A change to a
  seed's row count changes the statistics of every gate that reads the table: run them all, not
  only the one the change was for.
  How a plan gate measures work is in `ratchet-backend:postgres-node-performance-tuning`.
- An in-memory queue stand-in does not prove production ordering, retry backoff, or
  deduplication. Assert the queue options the code sets, and test transport behavior against the
  real queue under an isolated key prefix and random queue names.
- Do not replace an internal enqueue with a typed fake in the test of a job that enqueues its
  own continuation. The fake accepts a job the real queue drops, such as one re-added under its
  own active deduplication id.
- Register an event listener before the mutation that produces the event.
- Assert persisted state, emitted work, or the externally visible result. Assert authorization
  and retry behavior at the boundary.

## Next.js: components, routes, server boundaries

- Mock navigation, headers, cookies, and server-only APIs at the framework edge, not inside the
  component or route under test.
- Test a component through its rendered output and user-visible state.
- Build API responses with typed factories, not inline partial objects. Do not test framework
  internals.
- When request scope, hydration, a browser API, or server module resolution cannot be represented
  faithfully, move the assertion to an integration or browser test. Do not widen a unit-test mock
  to fake it.

A consuming repository owns project selection, database and queue setup, shared mock helpers,
fixture names, and coverage policy.
