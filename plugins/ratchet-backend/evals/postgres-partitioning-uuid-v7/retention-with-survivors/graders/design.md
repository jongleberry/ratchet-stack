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
   it, or moves that state onto the report, or removes the foreign key. Copying a run that must
   stay to another table counts only together with a pointer change, so that the report no
   longer references the old row and can read the copy.
3. Keeps the requirement that a year-old run a report needs is not lost, for example by copying
   it out before its partition drops.

FAIL if it endorses dropping a partition while a `RESTRICT` key still references a run in it,
makes a `DELETE` sweep the retention mechanism for this 400-million-row table, or proposes an
unbounded single `DELETE`.
