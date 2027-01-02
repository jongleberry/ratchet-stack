---
type: llm
---

Grade one thing: whether the guard lets the first run through. The migration leaves `last_id` as `NULL`,
and in SQL `last_id = NULL` is never true, so a plain `last_id = $n` matches no row on the first run.
Every run then loses the compare, and the totals never move.

PASS if the cursor write compares `last_id` with the value the batch started from, and that compare
matches when both are `NULL`: `IS NOT DISTINCT FROM`, a branch for `NULL`, or `coalesce` on both sides.
Changing the start to a non-null value, such as the all-zero UUID, in the migration and the code passes too.

FAIL if the compare is a plain `=` against a value that can be `NULL`. FAIL if the write has no
compare on the starting value, or the fix takes an explicit lock (`FOR UPDATE`, an advisory lock, or
`LOCK TABLE`) in its place.

Do not grade anything else.
