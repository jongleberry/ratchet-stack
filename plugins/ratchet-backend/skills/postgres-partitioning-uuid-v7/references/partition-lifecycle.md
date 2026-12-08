# Partition lifecycle

UUIDv7 ordering supports range bounds and index-friendly time windows. Generate bounds from time
instead of extracting timestamps in predicates; use a generated timestamp only when application
semantics require one. Partition on the range key that queries and retention actually constrain.

For a table that is partitioned, choose a lifecycle. Pre-create future ranges before writes need them, or use on-demand ranges:
`RANGE (id)` with a DEFAULT partition, split into explicit ranges on demand, and a guarded drop
that refuses drops inside the retention window or under legal hold. Move or check rows in the
DEFAULT partition that belong to the range before dropping it. Maintain a default partition
only with an explicit attachment plan. Before attaching a populated range, prove the default partition excludes that range
or move conflicting rows; otherwise attachment can scan and lock the default partition.

## Row-delete retention

The default retention for a table that is not high-churn. One job, run on a schedule:

```sql
-- one batch, in its own short transaction; cap batches per run and stop on a short page
DELETE FROM audit_events WHERE id IN (
  SELECT id FROM audit_events
  WHERE id < min_uuidv7(now() - interval '7 years')      -- exact window, not whole months
    AND NOT EXISTS (SELECT 1 FROM legal_holds h WHERE h.event_id = audit_events.id)
  ORDER BY id LIMIT 5000);
```

- The id range bound uses the primary key index, so each batch touches only old rows. Cap the
  batches per run and resume next run; see `ratchet-backend:bounded-iteration`.
- A hold is a predicate, so a held row simply stays; no copy-out, no hold-table rebuild, no parent
  lock. Releasing the hold makes the next run delete it.
- The predicate alone races: a hold committed after the batch's snapshot does not stop the delete.
  Give the hold a foreign key to the row it holds, without a cascade (`NO ACTION` or `RESTRICT`).
  Placing a hold then locks the row, and a delete that races it fails on the key instead of
  removing a held row. Treat that failure as a failed batch to retry, not as rows purged. On a
  split table the same key makes `DETACH` fail while a held row is in the range, so that range
  is not dropped; see [retiring a partition](#retiring-a-partition).
- A live row that points at history with a foreign key blocks the delete of the rows it points
  at (under `NO ACTION` or `RESTRICT`); the predicate skips them, or the job nulls the pointer
  first. The pointer rules in [retiring a partition](#retiring-a-partition) otherwise do not apply.
- Autovacuum reclaims the space; no partition create or drop job exists to fail.

## Starting unsplit and splitting later

- **Only the UUIDv7 key is unique:** create the parent `PARTITION BY RANGE (id)` and one child
  `FOR VALUES DEFAULT`. Queries, indexes, and the primary key already include the partition key.
  Reads behave as on an ordinary table.
- **Another unique key is needed** (a natural key, an idempotency key): keep an ordinary table,
  so the constraint stays enforceable. To split later, preserve the same uniqueness in a separate
  table and enforce it transactionally on every write before attaching the old table as the
  `DEFAULT` of a new `RANGE (id)` parent. Adding `id` to the unique key does not preserve
  uniqueness of the original key. Then split ranges out of the default as in the next section.
- **Foreign keys follow the conversion.** A key that references the old table, such as a hold's,
  still targets only that table once it is the `DEFAULT` partition, so rows in a new partition
  reject it. In the same change, re-point each one at the new parent (PostgreSQL 12 and later):
  add the new key `NOT VALID`, `VALIDATE CONSTRAINT` in a separate transaction, then drop the old.
  Two limits: a key that references a natural key without `id` cannot move to a parent
  partitioned by `id`, so first change it to reference `id`, or keep the table ordinary; and before
  PostgreSQL 18, a partitioned referencing table cannot take a `NOT VALID` key, so add that one
  validated, in a quiet window.
- **Splitting.** Compare the table's measured row count with its declared minimum and high-water
  mark. Below the minimum, do not split. At the high-water alert, add explicit ranges (not a
  scheduled job that creates one per month) that start ahead of writes, and leave the existing
  rows in `DEFAULT`; the row delete retires them. Even an empty range added beside a non-empty
  `DEFAULT` makes the attach (or `CREATE TABLE ... PARTITION OF`) scan the whole default under a
  lock that blocks its writes, so add each one by the `CHECK` sequence in the next section: the
  default's `NOT VALID` check that excludes the range (step 1), validated (step 4), before the
  attach (step 5). Step 3 moves nothing when no row is in the range yet. Moving historical rows out of `DEFAULT`, which
  the next section describes, is a separate planned migration, and for a referenced table (one
  with hold keys or pointers into it) that section does not apply as written. Keep the row-delete
  retention running: dropping a range wholly past retention only saves its deletes.

## Adding a range while the default partition holds rows

A populated `DEFAULT` partition overlaps every range you add. `ATTACH PARTITION` fails if the
default holds a row in the new range, and otherwise scans the whole default to prove it holds
none, under an `ACCESS EXCLUSIVE` lock on the default (and on the new table). Writes to the table
that route to the default wait for that scan. A bare `CREATE TABLE ... PARTITION OF` does the
same check. Skip both scans with `CHECK` constraints that prove the answer first (checked on
PostgreSQL 18, which logs `... is implied by existing constraints` at `DEBUG1` when it skips):

```sql
-- 1. FIRST: block the range in the default. Without a validated CHECK on the default that
--    excludes the range, step 5 scans the whole default under ACCESS EXCLUSIVE. NOT VALID is
--    instant, and from now on a row routed to the default for this range fails instead of landing
--    where it must move.
ALTER TABLE events_default ADD CONSTRAINT events_default_not_2026_12
  CHECK (NOT (id >= $lo AND id < $hi)) NOT VALID;

-- 2. The new range, standalone, with the parent's defaults, CHECK constraints and indexes. The
--    attach requires the parent's CHECKs, so copy them now, before any row moves.
CREATE TABLE events_2026_12 (LIKE events INCLUDING DEFAULTS INCLUDING CONSTRAINTS INCLUDING INDEXES);

-- 3. Move the range's rows, in batches if there are many. Each batch is its own transaction.
WITH moved AS (
  DELETE FROM events_default WHERE ctid IN (
    SELECT ctid FROM events_default WHERE id >= $lo AND id < $hi LIMIT 10000)
  RETURNING *)
INSERT INTO events_2026_12 SELECT * FROM moved;   -- repeat until it moves 0 rows

-- 4. Validate both checks. SHARE UPDATE EXCLUSIVE: reads and writes of other rows continue.
ALTER TABLE events_default VALIDATE CONSTRAINT events_default_not_2026_12;
ALTER TABLE events_2026_12 ADD CONSTRAINT events_2026_12_bound
  CHECK (id >= $lo AND id < $hi) NOT VALID;
ALTER TABLE events_2026_12 VALIDATE CONSTRAINT events_2026_12_bound;

-- 5. Attach. Both scans are skipped, so the exclusive locks last only as long as the catalog change.
ALTER TABLE events ATTACH PARTITION events_2026_12 FOR VALUES FROM ($lo) TO ($hi);

-- 6. Drop the now-redundant checks.
ALTER TABLE events_2026_12 DROP CONSTRAINT events_2026_12_bound;
ALTER TABLE events_default DROP CONSTRAINT events_default_not_2026_12;
```

- Before step 1, check two things the move depends on, because step 3 deletes rows from the
  table and adds them back only at step 5:
  - **Readers.** A moved row is in no partition of `events` until the attach, so a query through
    the parent misses every batch already committed. Run the move when nothing reads the range,
    or when readers can miss it for that long. If reads of the range must stay complete, copy
    instead of moving, then in one transaction delete the range from the default and attach: the
    attach then scans the default under `ACCESS EXCLUSIVE`, which is the cost of never hiding a
    row.
  - **Incoming foreign keys.** List those that reference the parent or the default partition:
    `SELECT conrelid::regclass, conname FROM pg_constraint WHERE contype = 'f' AND confrelid IN ('events'::regclass, 'events_default'::regclass)`.
    The batch deletes fire them: `ON DELETE CASCADE` deletes the referencing rows for good, and a
    restricting key fails the batch. When the table is referenced, this recipe does not apply as
    written; plan how each reference survives the cutover, and compare the referencing rows'
    counts before and after.
- Only a `VALID` constraint lets the attach skip a scan. A `NOT VALID` one is enforced on new
  rows but does not count, so step 4 is not optional. The default's check needs to exclude only
  the new range; the default's other ranges were already excluded when they were attached.
- Step 1 is the write block. From then until the attach, an insert for the range through the
  parent fails with a check violation, and the add itself takes `ACCESS EXCLUSIVE` on the default
  for an instant, so set a short `lock_timeout` and retry. Run it when nothing writes the range
  yet, such as a range created ahead of its time. A range that is taking writes now has no
  version of this that skips the work: the default holds its live rows, so either writers wait
  for the scan, or they fail. Avoid it by creating each range before its first write, so the
  default never collects them.
- `INCLUDING INDEXES` gives the new table the parent's primary key and unique indexes, so the
  attach reuses them instead of building them under the lock. `INCLUDING CONSTRAINTS` copies the
  parent's `CHECK` constraints, without which the attach fails after every row has moved.
- Make the bound in the check match the partition bound exactly, with the same literals.
  A check that is looser than the bound proves nothing.

Every primary or unique constraint on a partitioned table must include its partition key. Verify
pruning with predicates on that key, including joins whose other side needs an equivalent range
condition. UUIDv7 values are time ordered, not a promise that independently generated identifiers
have a strict ordering relationship.

## Retiring a partition

A range of a split table is dropped only when no row in it is held or pointed at. When a hold
has the foreign key that row-delete retention requires, `DETACH` fails while a held row is in the
range, so that range stays; the batched row delete retires its unheld rows, and the range drops
on a later run once the hold is released. This guard needs the hold's key to reference the
partitioned parent. A key that references a child directly does not stop the detach: the detach
commits, the drop then fails, and the held row has already vanished from queries through the
parent. Re-point such a key at the parent before any retention detaches that child. Copying held rows out, as below, is for a table whose
hold has no foreign key to it, such as one that may never run a `DELETE` against its data; the
lock protocol below then closes the race that the key would close. The steps below assume that
case.

Checked on PostgreSQL 18.7, with a live table whose column references the partitioned parent:

- `DROP TABLE` of an attached partition fails while the FK exists, even when no row references
  it and whatever the `ON DELETE` action: `cannot drop table h_1 because other objects depend on
  it`, `constraint live_latest_fkey on table live depends on table h_1`.
- `ALTER TABLE h DETACH PARTITION h_1`, plain or `CONCURRENTLY`, fails while a row references the
  partition: `removing partition "h_1" violates foreign key constraint "live_latest_fkey_1"`,
  `Key (latest)=(...) is still referenced from table "live"`. With no row referencing it, the
  detach succeeds and the detached table can then be dropped.
- A foreign key can reference one partition directly instead of the parent. It does not block
  the detach, and it stays on the detached table, so the `DROP TABLE` still fails with `cannot
  drop table h_1 because other objects depend on it` until that constraint is dropped.

So run the retirement step in one job, and keep writers from adding a new reference into the
partition from before the pointer cleanup until the drop. Start that restriction first, then wait
for every transaction that may write such a reference and began earlier to finish, because the
cleanup `UPDATE` does not see a reference committed after it starts. Then: copy held rows to the
hold table, clear the pointers into the partition
(`UPDATE live SET latest = NULL WHERE latest >= $lo AND latest < $hi`), detach the partition,
copy any row held since the first copy, drop any foreign key that references the
partition itself rather than the parent (find them with
`SELECT conrelid::regclass, conname FROM pg_constraint WHERE confrelid = 'h_1'::regclass`), then
drop the table. Detaching does not stop writes to a separate hold registry, so a hold recorded
after the second copy would be lost with the partition. Either reject new holds on rows of that
partition from before the first copy through the drop, or have a new hold copy its own row. A
pointer with no foreign key has none of this: the drop just succeeds. A foreign key on the
partition itself does not fail the detach, so a reference written after the clear step is not
caught and dangles once the key and the table are dropped; that is why writers are held off until
the drop, by whatever mechanism the application has, since `DETACH ... CONCURRENTLY` spans
transactions and no one lock covers it. A foreign key on the parent fails the detach instead.

### Where held rows go

- **A hold table.** Readers of held data read it as well as the parent, and releasing a hold
  deletes the row from it, unless the hold table is itself partitioned and retired the same way.
- **A replacement partition.** In the retirement transaction, detach the old child, create a
  child with the same range, attach it, copy the held rows back through the parent, and drop the
  old child. Readers keep reading the parent, and no row is deleted. Each later retirement run
  rebuilds the child again while it holds rows whose hold was released, and drops it once no
  hold remains. The plain detach holds an `ACCESS EXCLUSIVE` lock on the parent until the
  transaction ends, so every read and write of the table waits for the copy: cap the held rows
  copied per run, and refuse the rebuild above the cap.
- **Never `DEFAULT`.** The default partition spans every range, so it never drops as a range does
  and empties only by `DELETE`. A row parked there also blocks attaching any partition whose range
  it falls in.

Both destinations follow the steps above except where the held rows are copied from. The
hold-table path copies them to the hold table before the detach and again after it. The
replacement path copies them once, from the detached old child back through the parent.

Both clear the pointers into the partition before the detach. On the hold-table path they stay
cleared: the held row has left the parent, so a pointer restored to it would fail its foreign
key. On the replacement path the copy keeps the same key in the parent, so in the same
transaction:

- before the clear, save each cleared row's key and its old pointer;
- after the copy, restore the saved pointers whose target is still held;
- recreate on the replacement child any foreign key that referenced the old child directly,
  since it was dropped with the old child.

Reinserting a held row runs the parent's `BEFORE INSERT` triggers and recomputes its generated
columns, so check both before rebuilding. A trigger that sets a column from current state, such as
a timestamp or a status, rewrites the held row, which then no longer matches what was held. Either
refuse the rebuild for that table, or have the trigger keep the inserted values only under a
transaction-local setting that the rebuild sets with `SET LOCAL`. Never disable the trigger: other
writes in that window would skip it. Copy the held rows into a temporary table created
`ON COMMIT DROP`, with the cap plus one as that copy's `LIMIT`, so a copy above the cap refuses the
rebuild. Before dropping the old child, check that the reinserted rows equal the copied ones, not
only that the counts match: a trigger or a generated column that changed a value leaves the count
the same. Compare each row's text form (`t::text`), joined on the key, and refuse the rebuild if
any row differs. Type equality would miss a change: `citext` equality ignores case, and `json`,
`xml`, and `point` have no equality operator. The text form keeps case and, with
`extra_float_digits` at 1 (the default since PostgreSQL 12), every float digit; set it with
`SET LOCAL` if the session lowers it.

One transaction needs a plain `DETACH`, not `CONCURRENTLY`. The race above applies to both
paths. Do not table-lock the hold registry to close it. Have the transaction that places a hold
also read the held row through the parent, by an indexed predicate on its key, and run the
retirement with a plain `DETACH` in one transaction:

- That read's `ACCESS SHARE` conflicts with the `ACCESS EXCLUSIVE` the plain `DETACH` takes on the
  parent. Take that lock as the retirement's first statement
  (`LOCK TABLE ONLY parent IN ACCESS EXCLUSIVE MODE`, so it does not also lock every sibling
  partition), before the first copy: the `DETACH` takes the
  same lock anyway, and taken at the `DETACH` it comes too late, since a hold that commits after
  the copy and before the lock is missed. It must come before any other statement, including
  saving the pointers: under `REPEATABLE READ` or `SERIALIZABLE` the first statement fixes the
  snapshot, so a hold that commits while the lock waits stays invisible to the copy. Under
  `READ COMMITTED`, each statement after the lock sees it. Taken first, the lock blocks every
  read of the parent for the whole retirement, not only the `DETACH`; the cap on held rows bounds
  that. If the hold comes first, the retirement cannot take its
  lock, gives up, and retries later; that run sees the hold. Take the lock under a short `lock_timeout`, not `NOWAIT`: every
  read of the parent holds `ACCESS SHARE`, so on a table with steady reads `NOWAIT` fails on every
  run. Keep the timeout short, because while the retirement waits, new readers queue behind it.
- If the retirement comes first, the hold waits and lands after the drop, the same as a hold
  placed after the data expired, and finds no row to protect.
- Index the held key on every partitioned table a hold protects, so the read touches one row.

`SERIALIZABLE` does not close this race: it does not track `DETACH` or `DROP`, and the hold writer
does not read the rows the retirement copies. `DETACH ... CONCURRENTLY` takes no lock that
conflicts with that read, so on that path reject new holds on the partition's rows until the drop,
as above.

## Parent lower bound

A child table partitioned `RANGE (id)` prunes when a reader bounds the child id. A reader that
starts from the parent can derive that bound from the parent's UUIDv7 id, assuming a child is never
older than its parent:

```sql
SELECT item.id, item.body
FROM order_items AS item
WHERE item.order_id = $1
  AND item.id >= min_uuidv7($2::timestamptz - $3::interval);
```

`$2` is the parent's creation time and `$3` the clock skew allowance. The bound is safe only when
both hold:

- Every writer sets `order_id` at insert, to an order that already exists, and never re-points the
  row to a newer order.
- Nothing mints child ids from a historical time: imports, backfills, and seeds.

Counterexample: `articles` clustered into a `stories` row created later. Each article id is older
than its story id, so `article.id >= min_uuidv7(story time - skew)` silently drops the older
articles. Bound such a read by the child's own window instead.

## Declaring cross-partition reads

A statement that must read every partition says so, with a reason, on the statement itself:

```sql
-- cross-partition: nightly integrity check compares order_items totals with orders
SELECT order_id, sum(quantity) FROM order_items GROUP BY order_id;
```

Do not exempt the whole table. A table-wide exemption also silences the check for every future
query on that table, including one that forgot its partition key predicate.
