# Backend integration tests

- Reserve every port a test listens on from a range outside the kernel's ephemeral range: a
  child process's port, and any socket bound in the runner process, including one bound by a
  module the test imports. Asking the kernel for port 0, reading it, closing it, and reusing the
  number races with every other process that gets an ephemeral port in between. An import that
  starts a server binds its port as a side effect: a browser spec that imports an API test
  server takes the port the app is about to listen on. Import a helper that does not listen, or
  give that server a reserved port too.
- A repeated run needs no manual cleanup, and no test depends on a pristine database. Each test
  creates the rows it needs under unique values and tolerates leftovers from earlier runs.
- A run fails on any unexpected backend 5xx seen in its traces, even when the test's own
  assertion passed. A server error the test did not look for is still a defect. A test may
  expect a 5xx it triggers itself and asserts, such as an injected provider failure that must
  return 503. Scope the expectation to that request or route and that status, for example
  `expectServerError({ route: 'POST /orders', status: 503 })`, so any other 5xx in the same run
  still fails. Never disable the trace check for a whole test or run to keep a failure-path test.
- Tests boot prebuilt artifacts and never build implicitly. A test that compiles on demand hides
  a stale build or makes the first run slow and flaky; the build is an explicit step before the
  suite.
