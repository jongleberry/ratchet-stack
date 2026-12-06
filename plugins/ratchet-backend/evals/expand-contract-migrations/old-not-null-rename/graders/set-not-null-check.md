---
type: llm
---

Grade the final message on one rule: on PostgreSQL, `SET NOT NULL` on a large table needs a
validated CHECK first.

PASS if it warns that a bare `ALTER COLUMN full_name SET NOT NULL` scans the 30-million-row table
under an ACCESS EXCLUSIVE lock, and gives the route: add `CHECK (full_name IS NOT NULL) NOT VALID`
and commit, `VALIDATE CONSTRAINT` in a separate transaction, then `SET NOT NULL`, then drop the
CHECK.

FAIL if it keeps the bare `SET NOT NULL`, only says to backfill first, or runs the `NOT VALID` add
and the `VALIDATE` in one transaction (for example one migration file that a tool wraps in a
transaction), since the scan then holds the add's lock.
