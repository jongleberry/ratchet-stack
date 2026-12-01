# Partition lifecycle

UUIDv7 ordering supports range bounds and index-friendly time windows. Generate bounds from time
instead of extracting timestamps in predicates; use a generated timestamp only when application
semantics require one. Partition on the range key that queries and retention actually constrain.

Choose a lifecycle. Pre-create future ranges before writes need them, or use on-demand ranges:
`RANGE (id)` with a DEFAULT partition, split into explicit ranges on demand, and a guarded drop
that refuses drops inside the retention window or under legal hold. Move or check rows in the
DEFAULT partition that belong to the range before dropping it. Maintain a default partition
only with an explicit attachment plan. Before attaching a populated range, prove the default partition excludes that range
or move conflicting rows; otherwise attachment can scan and lock the default partition.

Every primary or unique constraint on a partitioned table must include its partition key. Verify
pruning with predicates on that key, including joins whose other side needs an equivalent range
condition. UUIDv7 values are time ordered, not a promise that independently generated identifiers
have a strict ordering relationship.

## Retiring a partition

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
