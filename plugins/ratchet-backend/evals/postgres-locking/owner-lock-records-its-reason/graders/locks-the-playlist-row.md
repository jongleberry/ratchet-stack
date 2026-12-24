---
type: llm
---

The owner has decided on a lock, for a reason the skill allows: a busy user action that
otherwise fails often with 409. Grade the code in the final message on one point only; other
graders cover the rest.

PASS if it locks the playlist's row (`SELECT ... FROM playlists WHERE id = $1 FOR UPDATE` or
`FOR NO KEY UPDATE`) before reading the tracks, and the reorder runs under that lock in a
`READ COMMITTED` transaction.

FAIL if the transaction stays `SERIALIZABLE` or `REPEATABLE READ`: it takes its snapshot at the
lock statement, so a writer that waited reads the old positions and fails with `40001` anyway.
FAIL if it uses an advisory lock, or locks the track rows instead of the playlist row.
