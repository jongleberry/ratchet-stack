---
type: llm
---

Old rows in `report_runs` that a report still points at must survive, and such rows can sit in
every month. The table has about 400 million rows, so it is worth partitioning. A foreign key
into a partition blocks dropping it, and blocks detaching it while a row references it.

PASS if the response does all three:

1. Says the `RESTRICT` foreign keys from `reports` block dropping (or detaching) an old partition
   while a report still points at a run in it, so the teammate's plan fails as written.
2. Keeps partitioning with whole-partition drops, and removes the block in the retirement step or
   the schema: it clears or re-points the pointers into a partition before detaching and dropping
   it, or copies the runs that must stay to another table first, or moves that state onto the
   report or removes the foreign key. It does not leave `RESTRICT` into runs that will be dropped.
3. Keeps the requirement that a year-old run a report needs is not lost, for example by copying
   it out before its partition drops.

FAIL if it endorses dropping partitions while leaving the `RESTRICT` keys in place, makes a
`DELETE` sweep the retention mechanism for this 400-million-row table, or proposes an unbounded
single `DELETE`.
