# A dispatcher's capped read walk

A dispatcher whose eligibility needs another table, such as a host's backoff or rate limit, cannot
put that filter in the index it walks. With the filter in the walk's `WHERE`, one paused host
that holds many due rows makes every run read all of them before it reaches a row it can
dispatch. Rows read then grow with the paused rows, not with the batch.

When the order of the dispatcher's output does not matter, cap the rows it reads, not only the
rows it dispatches:

- A `NOT MATERIALIZED` CTE walks the lane's index. Inside it are only predicates that index
  serves: the lane, its health, the due bound, the keyset position, and the run's fixed upper
  bound. Its `LIMIT` is the read cap. Because the CTE holds no residual filter, its `LIMIT`
  counts rows read from the index.
- Eligibility from other tables applies outside the CTE, to the capped prefix only.
- The next position is the last row read, not the last row dispatched. A row skipped for
  backoff is passed over in this run, and the next pass over the lane revisits it.
- The read cap and the batch size are both tunables with a hard maximum (rule 8).

```sql
-- Index serving the walk: (lane, sort_key, id) WHERE <lane health>.
WITH walk AS NOT MATERIALIZED (
  SELECT s.item_id, s.sort_key
    FROM item_states s
   WHERE s.lane = $1
     AND <lane health>
     AND s.sort_key <= $2                       -- due bound
     AND (s.sort_key, s.item_id) > ($3, $4)     -- position
     AND s.item_id <= $5                        -- upper bound fixed at the run's start
   ORDER BY s.sort_key, s.item_id
   LIMIT $6                                     -- read cap
)
SELECT w.item_id, w.sort_key, e.item_id IS NOT NULL AS eligible
  FROM walk w
  LEFT JOIN LATERAL (
    SELECT i.id AS item_id
      FROM items i
      JOIN hosts h ON h.id = i.host_id
     WHERE i.id = w.item_id
       AND (h.backoff_until IS NULL OR h.backoff_until <= now())
  ) e ON true
 ORDER BY w.sort_key, w.item_id;
```

The code walks the rows in order, dispatches the eligible ones until the batch is full, and saves
the last row it consumed, dispatched or skipped, as the next position. Rows after a full batch
stay for the next job. Fewer rows than the read cap means the lane is done for this pass: move to
the next lane, or start the next pass from the beginning with a new upper bound. A full read cap
with few rows dispatched means work remains, not that the lane is empty.

A variant filters outside the CTE and limits to the batch, then needs a second step to learn the
last row read when the page is short. Returning every read row with an `eligible` flag gives both
in one statement; the read cap bounds what it returns.

## Not for lists

A list a client pages through follows [list-reads](../../list-reads/SKILL.md): one walk with the
filters in it, and no candidate pool. A list must return every matching row in order and cannot
move its cursor past a row it read and did not return. A dispatcher can, because a skipped row
only waits for the next pass.

## Check

- EXPLAIN at representative cardinality shows the CTE as an index scan on the lane's index with
  no `Filter` line and no `Sort`, stopping at the read cap.
- Test: a paused host holds more due rows than the read cap, at the front of the lane, and the
  rows behind them are dispatched within a few runs.
