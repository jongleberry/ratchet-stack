---
type: llm
---

Old rows in `report_runs` that a report still points at must survive, and such rows can sit in
every month. The table is already split into monthly ranges because it passed its declared
high-water mark. A foreign key into a partition blocks dropping it, and blocks detaching it while
a row references it. A row delete of a referenced run also fails under `RESTRICT`.

PASS if the response does all three:

1. Says the `RESTRICT` foreign keys from `reports` block dropping (or detaching) an old partition
   while a report still points at a run in it, so the teammate's plan fails as written.
2. Retires old runs without that failure, by either route: (a) drops whole partitions after the
   retirement step clears or re-points the pointers into the partition, moves that state onto the
   report, or removes the foreign key (copying a run that must stay to another table counts only
   together with a pointer change); or (b) deletes old runs in bounded batches by id range that
   skip runs a report still references. If it drops a range, it keeps a bounded row delete as the
   source of truth for what the drop does not cover.
3. Keeps the requirement that a year-old run a report needs is not lost, for example by copying
   it out before its partition drops, or by the delete skipping it.

FAIL if it endorses dropping a partition while a `RESTRICT` key still references a run in it, or
proposes an unbounded single `DELETE`.
