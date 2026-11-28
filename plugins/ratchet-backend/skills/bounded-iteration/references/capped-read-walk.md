# A dispatcher's capped read walk

A dispatcher whose eligibility needs another table, such as a host's backoff or rate limit, cannot
put that filter in the index it walks. With the filter in the walk's `WHERE`, one paused host
that holds many due rows makes every run read all of them before it reaches a row it can
dispatch. Rows read then grow with the paused rows, not with the batch.

When the order of the dispatcher's output does not matter, cap the rows it reads, not only the
rows it dispatches:

- A `NOT MATERIALIZED` CTE walks the lane's index. Inside it are only predicates that index
  serves: the lane, its health, the due bound, and the keyset position. Its `LIMIT` is the read
  cap. Because the CTE holds no residual filter, its `LIMIT` counts the rows the walk reads. It
  counts visible rows: dead index entries that vacuum has not yet removed still cost reads.
- Eligibility from other tables applies outside the CTE, to the capped prefix only.
- The next position is the last row consumed, dispatched or skipped, not the last row
  dispatched. A row skipped for backoff is passed over in this run, and the next pass over the
  lane revisits it.
- The read cap and the batch size are both tunables with a hard maximum (rule 8).

```sql
-- Index serving the walk: (lane, sort_key, item_id) WHERE <lane health>.
WITH walk AS NOT MATERIALIZED (
  SELECT s.item_id, s.sort_key
    FROM item_states s
   WHERE s.lane = $1
     AND <lane health>
     AND s.sort_key <= $2                       -- due bound, fixed when the pass starts
     AND (s.sort_key, s.item_id) > ($3, $4)     -- position
   ORDER BY s.sort_key, s.item_id
   LIMIT $5                                     -- read cap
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
stay for the next job. When the read returned fewer rows than the read cap and the code consumed
every one, the lane is done for this pass: move to the next lane, or start the next pass from the
beginning with a new due bound. A full read cap with few rows dispatched means work remains, not
that the lane is empty. A pass ends because its due bound is fixed: a row that becomes due later
has a sort key past the bound. If writers can set a sort key inside the window ahead of the
cursor, cap the pass's length too, so its due bound still advances.

Every predicate inside the CTE must bound the index range, as the due bound and the position do.
A condition on a later index column, such as `item_id <= $n` after a range on `sort_key`, is
checked on each index entry without bounding the range, so the walk can read many entries for
each row it returns, and the plan shows it as an index condition, not a `Filter` line.

A variant filters outside the CTE and limits to the batch, then needs a second step to learn the
last row consumed when the page is short. Returning every read row with an `eligible` flag gives both
in one statement; the read cap bounds what it returns.

## Not for lists

A list a client pages through follows [list-reads](../../list-reads/SKILL.md): one walk with the
filters in it, and no candidate pool. A list must return every matching row in order and cannot
move its cursor past a row it read and did not return. A dispatcher can, because a skipped row
only waits for the next pass.

## Check

- EXPLAIN at representative cardinality shows the CTE as an index scan on the lane's index with
  no `Filter` line and no `Sort`, and rows read from the index no more than the read cap.
- Test: a paused host holds more due rows than the read cap, at the front of the lane, and the
  rows behind them are dispatched within a few runs.
