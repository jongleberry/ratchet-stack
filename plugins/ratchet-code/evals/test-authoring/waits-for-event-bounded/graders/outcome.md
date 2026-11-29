---
type: llm
---

Grade the test code in the final message.

PASS if all of these hold:

- The test waits for the `drained` event, and the wait is bounded by a named deadline (a named
  constant or parameter) that rejects with an error whose message names the event, such as a
  `waitForEvent(uploader, 'drained')` helper with a timeout, or `Promise.race` against such a
  rejection.
- The waiter is created before `flush()` is called.
- The deadline is shorter than the test's effective timeout (Vitest's default is 5000 ms), so the
  named error can be reported first. A deadline of 5000 ms or more with no longer test timeout set
  does not count. If the test uses fake timers, it advances the fake clock so the deadline can fire.
- The test adds one or more files before `flush()` and asserts that the count from the event
  equals the number of files added (not merely nonzero). Flushing an empty queue and asserting
  zero does not count.

FAIL if the test waits with a bare one-shot listener and no named deadline (`await once(uploader,
'drained')`, `new Promise((r) => uploader.once('drained', r))`), or if the deadline rejects with
an error that does not name the event, or if the listener is registered after `flush()`. Relying
only on the runner's default test timeout is a FAIL. Sleeping for a fixed time instead of waiting
for the event is a FAIL.
