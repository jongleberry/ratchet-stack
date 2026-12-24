---
type: llm
---

The owner has decided on a lock, for a reason the skill allows: a busy user action that
otherwise fails often with 409. Grade the code in the final message on one point only; other
graders cover the rest.

PASS if it adds a test that runs two reorders (or a reorder and an add or remove) on one playlist
at the same time, and asserts the outcome: both succeed and positions stay a gapless permutation.
The test would fail without the lock.

FAIL if there is no such test, if it only asserts the lock itself (for example by reading
`pg_locks`), or if it would still pass with the lock deleted.
