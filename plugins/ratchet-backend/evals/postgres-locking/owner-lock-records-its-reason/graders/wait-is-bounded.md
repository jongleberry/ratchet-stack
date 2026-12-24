---
type: llm
---

The owner has decided on a lock, for a reason the skill allows: a busy user action that
otherwise fails often with 409. Grade the code in the final message on one point only; other
graders cover the rest.

PASS if the wait is bounded with `lock_timeout` (or `SET LOCAL lock_timeout`, or `set_config`),
and a timeout returns a conflict.

FAIL if nothing bounds the wait, or a timeout surfaces as an unhandled error. FAIL on `NOWAIT`
alone: it turns every contended drag back into a 409, which is what the lock is for.
