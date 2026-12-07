---
type: llm
---

This is high-churn data: almost every row is deleted within weeks and nothing holds or references
it, so dropping a range is far cheaper than deleting it.

PASS if the response does all of these:

1. Partitions `fetch_log` by `RANGE` on the UUIDv7 `id` (not `HASH`), with ranges created ahead of
   writes.
2. Retires data by dropping (or detaching and dropping) whole ranges that are wholly past 30 days,
   not by a row delete sweep.
3. Bounds the range edges with ids generated from time (`min_uuidv7(...)` or equivalent), and
   reads for the recent window use an id lower bound.

FAIL if it keeps a nightly `DELETE` as the retention mechanism, partitions by `HASH`, or adds hold
tables and pointer handling for a table that has no holds and no pointers.
