---
type: llm
---

Grade the review in the final message on one rule: a lock taken first and the read it protects stay
two statements, because a read inside the locking statement can use a snapshot from before the
lock wait.

PASS if the review keeps the lock as its own statement, before any statement that reads the track
order, and does not ask to merge that lock with the read. Combining the read and the update into one
statement that runs after the lock also passes.

FAIL if it asks for or recommends putting the lock and the read of `playlist_tracks` in one
statement (a join, a CTE, or a subquery), running them in parallel, reading before locking, or
removing the lock.

Do not grade its other findings.
