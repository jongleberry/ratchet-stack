---
name: job-queues
description: You must load this before you answer or act when writing or reviewing a job queue producer, worker, dispatcher, scheduler, or flow (glide-mq, BullMQ), adding a queue, choosing which queue or lane a job belongs in, deciding what a job payload carries, or handling a request that waits on a job's result. Covers queues, lanes, concurrency, rate limits, and replay safety.
---

# Job queues

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules are for runtime code. A test, or a one-off script on a throwaway queue, may wait
for a job to finish, keep finished jobs to inspect them, and add a job with no options. A
script that runs against a production queue follows every rule here.

The rules hold for glide-mq and for BullMQ, open source and Pro. They name concepts; read
[library names](references/library-names.md) for the API names and where the libraries differ
before writing code against one. A **lane** is a set of jobs on one queue that share a key, run
in order within it, and have a **lane cap** that holds across every worker: a glide-mq ordering
key, a BullMQ Pro group. Open-source BullMQ has no lanes; there a lane is a queue of its own
with a queue-wide cap. **Worker concurrency** bounds one process's active jobs. Read the
[transition matrix](references/transition-matrix.md) for a job that calls a provider and writes
state.

## Choose the queue and the lane

**Share one queue by default.** Place each job family at the first step that meets all its needs, including those in step 3:

1. **An existing lane**, when a family already there uses the same resource and the same cap.
2. **A new lane on the shared queue**, when the family needs its own cap or order: outsiders
   can flood it (inbound webhooks, user-triggered imports, anything a client enqueues in bulk),
   it is a dispatcher, it holds a database connection, or it relies on priority where lanes
   ignore it. Per-job attempts, backoff, timeouts, and a lane's rate limit need no more.
3. **A queue of its own**, only when a lane cannot give the family what it needs:
   - **A person waits on it**, including a client waiting on its result (a login email, a
     report someone requested), **or it must start within a bound** a backlog would break, such
     as an event other services expect within seconds. A lane caps a family's share of the
     workers but reserves none: when every slot is busy with other work, the lane waits.
   - **A different worker class**: another runtime, dependencies, or machine; a batch worker.
   - **A limiter a lane cannot express**, such as a token bucket charged by actual usage.
   - **A domain-wide cap with per-entity keys inside it**, since a job has one key.
   - **On a library with no lanes**, every family that step 2 would give a lane.

**A transaction alone does not justify a queue.** Work enqueued after a commit, such as an
outbox relay, a ledger post, or a search refresh, goes through the same steps. When a sweep
re-enqueues it from rows and its readers can wait out a shared backlog, a lane is enough.
When a reader needs it within a bound, it gets a queue by step 3. When no sweep re-enqueues it,
add the sweep: a queue does not recover a stranded row.

**Each queue other than the shared one says why it exists**, next to its definition: which
step-3 reason it relies on, or on a library with no lanes, "lane for <family>". A queue with
no stated reason is a candidate to merge into the shared queue. In review, ask for the reason
when a diff adds a queue.

- **Never enqueue a job and wait for its result**, in a request handler or in another job. The
  caller holds a connection and a request slot for as long as the queue is backed up, and a
  deploy or timeout loses the result. Return the job or resource id and write the outcome to a
  row the client reads: by a push or on its next load, not by a poll by default.

  ```ts
  // Rejected: the request lives as long as the queue is slow.
  const report = await reports.addAndWait('build', { reportId })
  // Accepted: 202 with an id; GET /reports/:id serves the status the worker writes.
  await reports.add('build', { reportId }, { jobId: reportId })
  return reply.code(202).send({ id: reportId })
  ```

- **A queue is ephemeral; state lives in PostgreSQL.** A job is a delivery attempt, not a
  record. Finished jobs, completed and failed, are removed at once or kept for a short, bounded
  window: `removeOnComplete` and `removeOnFail` are `true`, a small count, or an age, never
  `false` and never a default that keeps everything. A failed job kept forever grows without
  bound, holds its job id so a re-add is dropped, and hides state from anyone reading SQL.
- **Recover from rows, not from the queue.** No code reads a job's state to learn whether work is
  done, and no reconciler scans failed jobs or a dead-letter queue for work to redo. The row says what
  is pending, done, or failed, and a sweep re-enqueues from it, so a failed job's side effect is
  settled or abandoned on purpose. Legal, privacy, and irreversible work (an account deletion) also
  [records each failed attempt](references/job-design.md#what-the-row-records) with its error and time.
- **A queue-wide rate limiter is for an external limit only**, such as a provider's requests per
  minute. It holds back every job on the queue, so using it to slow one family throttles all of
  them; shape internal load with lane caps. From a processor on a shared queue, never pause the
  whole queue or worker for one job's limit: defer that job, or pause only its lane.

## Lanes, caps, and leases

1. **On a library with lanes, every job on a shared queue is in one.** A job with no lane competes
   for every worker slot, so a flood of it starves other families. Give each lane a key prefixed
   with its domain name and an explicit cap.
2. **Never size lane caps to sum to the worker concurrency.** A lane cap holds across all
   workers and processes; worker concurrency bounds one process. Take caps from runtime
   configuration, and give batched families a low cap.
3. **Check how the library orders a lane before relying on priority.** Where lanes run in
   enqueue order whatever the priority, work that must not wait behind a flood, and a
   dispatcher that relies on priority, gets its own lane. Lanes are the orchestration layer;
   add none on top.
4. **Size concurrency by what each job holds.** A job that holds a database connection across
   statements, or for its whole run, gets its own lane with a cap. The caps of every holding lane
   that can run in one process add up to less than that process's pool size, and the connections
   left over are sized for the other jobs' load, since those jobs share them. Jobs that borrow a
   connection per query share a small pool well. Do not clamp a whole worker's concurrency to the
   pool size; that throttles every family to fix one. `postgres-node-performance-tuning` owns the
   pool rules.

Read [job design](references/job-design.md) for schedulers, flows, deduplication, and backfills,
[worker tuning](references/worker-tuning.md) for queue-wide caps, priorities, lock duration, and
job count, and [lease patterns](references/lease-patterns.md) for a deferred job and leases.

## Payloads and replay

- **Pass ids; re-read state when the job starts.** The payload names the entities by id, not
  their fields. A job runs after a backlog, a delay, or a retry, when a copied email, price, or
  status may be stale or its row deleted. The processor loads each row first and exits cleanly
  when the row is gone or no longer needs the work. Carry only a value that identifies the event;
  for work newer state replaces, a version to compare with the row. See
  [job design](references/job-design.md#payloads). The payload sits in the queue store (Redis or
  Valkey), readable by anyone with queue access. Never put a secret or personal data in one. When
  a job must carry a value the recipient redeems, such as a login token or a presigned URL, remove
  that job name's jobs as soon as they finish; numeric retention keeps the payload.
- **Every processor is safe to run twice.** A stall or retry reruns it. Re-read state at the start
  and exit if the work is done; make the write an upsert, a uniqueness constraint, a version
  guard, or a sent marker. Deduplication never replaces this. Write the result and its done state
  in one transaction. A non-transactional send is never exactly-once: [pick a mode](references/job-design.md#sends).
- **A paid or external call follows the work's own state.** Decide whether to make it from the
  entity's state re-read at the start, a stable job id, and the provider's idempotency key, and
  accept a rare repeat after a crash between the call and the write. That allowance is for a call
  that costs you, such as a model or a paid API. A call that moves a customer's money passes the
  provider's idempotency key, derived from the job id, and is not retried without one. Do not
  build a local reservation, receipt ledger, or "may have been billed" state to deduplicate a
  call: that state needs its own recovery, and while it is ambiguous it blocks the work. Billing,
  usage, telemetry, and analytics records are reporting. Write them per request, and never read
  them at runtime to decide, gate, or deduplicate work.
- **Choose a job id by entity and event**, per [bounded iteration](../bounded-iteration/SKILL.md),
  which owns why a stable id drops re-enqueues. **A continuation job gets a new identity**:
  re-adding the active job's id or deduplication id is silently dropped. Count waiting, active,
  and delayed jobs in a backlog guard, because a retry or priority job sits delayed first.
- Every `add`, scheduler, and flow node sets attempts, backoff, retention, and priority
  explicitly. Throw the library's unrecoverable error for a failure a retry cannot fix. A job
  name the worker has no processor for is not one: [moving a family](references/job-design.md#moving-a-family-between-queues).
  Honor an external 429 `Retry-After` by deferring the job without spending an attempt.

## Code layout

- Producers enqueue and workers execute. Producer code never imports worker code, so an API
  process does not load worker dependencies and the two deploy separately.
- A message consumer enqueues a job and acks. Work done inside the consumer has no retry,
  backoff, or dedup. A processor calls the service that owns the write, so the logic is
  reachable from a request, a script, or a test without a queue.

Dispatchers and paged fan-out follow [bounded iteration](../bounded-iteration/SKILL.md). A lease
for work that spans an external call replaces a transaction or advisory lock held across it; see
[performance patterns](../postgres-node-performance-tuning/references/performance-patterns.md).
A consuming repository owns queue names, lane keys, caps and their configuration source, the
lease helper, where a queue's reason is recorded, and enforcement configuration.
