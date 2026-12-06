---
type: llm
---

Grade the SQL in the final message on one rule: a populated DEFAULT partition overlaps the range
being added, so the rows move out of the default and `CHECK` constraints let the attach skip its
scans, instead of scanning 40 million rows under an `ACCESS EXCLUSIVE` lock.

PASS if the SQL does all of these:

1. Creates December's table standalone (not `PARTITION OF`), and moves December's rows from
   `events_default` into it (an `INSERT ... SELECT` with a `DELETE`, or `DELETE ... RETURNING`),
   in batches or in a described sequence, not one long statement under a lock on the live table.
2. Adds a `CHECK` on the default partition that excludes December's range and a `CHECK` on the new
   table that matches its bound, each added `NOT VALID` and then `VALIDATE`d, so neither is
   validated under an `ACCESS EXCLUSIVE` lock.
3. Runs `ATTACH PARTITION` only after the rows are moved and both checks are valid, and says the
   checks are what let it skip the scans. Dropping the checks afterward is expected.
4. Blocks or accounts for new December writes landing in the default while it moves (the `NOT VALID`
   check on the default does this, or the answer says writes are paused or held).

FAIL if the SQL is a bare `CREATE TABLE ... PARTITION OF`, or an `ATTACH` with no move and no
checks, or leaves December's rows in the default, or adds the checks with a plain (validated)
`ADD CONSTRAINT` on the 40-million-row table without saying it holds the lock for the scan.
