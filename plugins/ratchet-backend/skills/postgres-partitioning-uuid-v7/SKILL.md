---
name: postgres-partitioning-uuid-v7
description: You must load this before you answer or act when writing or reviewing a partitioned table, a retention or partition migration, a query against a partitioned table, or a decision on whether to partition. Design PostgreSQL partitioning and partition pruning around UUIDv7 keys.
---

# PostgreSQL partitioning with UUIDv7

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

For schema names, references, and canonical table shapes, read
[postgres-schema-design](../postgres-schema-design/SKILL.md).

Do not partition by default. Partitioning is a cost (every unique key must include the partition
key, retirement needs pointer and hold handling), so a table pays it only when it has earned it.
Design so partitioning can be added later, and do not add it yet.

- **Retention is a bounded, batched row delete by UUIDv7 id range** (`id < min_uuidv7($cutoff)`,
  a few thousand rows per statement, one transaction each), with holds as a predicate in the
  delete (`AND NOT EXISTS (SELECT 1 FROM legal_holds ...)`) plus a non-cascading foreign key from
  the hold to the row, so a hold that commits mid-batch fails the delete. The window is exact: seven years is
  seven years, not whole months. Every history or audit table has a retention window, even one of
  years. See [row-delete retention](references/partition-lifecycle.md#row-delete-retention).
- **Partition automatically only high-churn data:** most rows are deleted within weeks and nothing
  holds them or points at them (crawl output, raw fetch logs). There, dropping a whole range is
  far cheaper than deleting it. Create ranges ahead of writes and drop the ones wholly past
  retention.
- **Every other table starts unsplit.** When its only unique key is the UUIDv7 key, make it
  `PARTITION BY RANGE (id)` with one `DEFAULT` child, so a later split is an operation, not a
  migration. When it needs another unique key (a partitioned table cannot enforce one without the
  partition key), keep an ordinary table and convert it later by attaching it as the `DEFAULT` of
  a new parent. See
  [starting unsplit](references/partition-lifecycle.md#starting-unsplit-and-splitting-later).
- **Split by measured size, never by guess.** Each table declares in its comment a minimum row
  count below which no one may split it, and a high-water mark that raises an alert. Pick both per
  table; this skill fixes no numbers. A split adds explicit ranges. Dropping a split range wholly
  past retention is a shortcut; the row delete stays the source of truth, so it still clears
  anything the drop would miss.

The rules below are for a table that is partitioned.

- A pointer from a live row into a partitioned table never blocks a partition drop. An FK into a
  partition blocks `DROP`, and blocks `DETACH` (also `CONCURRENTLY`) while any row references it,
  whatever its `ON DELETE` action, so `CASCADE` and `SET NULL` do not help. Prefer, best first: no
  pointer (state on the live row, or an indexed latest lookup bounded at the retention cutoff, which
  fits only a parent that cannot outlive the window and a reader that tolerates changes sorting out
  of commit order; see [history retention](../postgres-schema-design/references/table-shapes.md#history-retention));
  the FK kept and the retirement step clearing the pointers into a partition before it detaches
  it, then dropping any FK on that partition itself (it survives the detach and does not catch a
  new reference, so writers are held off, and earlier writers drained, from before the cleanup
  until the drop) and the table;
  a pointer with no FK that readers tolerate going missing, with the reason stated.
  Never `RESTRICT` into history that will be dropped. See
  [retiring a partition](references/partition-lifecycle.md#retiring-a-partition).
- Drop a range only when no row in it is held or pointed at. A hold with a foreign key (the
  default, see row-delete retention) blocks `DETACH`, so that range stays and the row delete
  retires it. Copy held rows out only where the hold has no foreign key and nothing may delete
  rows: to a hold table, or to a fresh partition of the same range that replaces the old one.
  Never to `DEFAULT`, which spans every range and empties only by `DELETE`. See
  [retiring a partition](references/partition-lifecycle.md#retiring-a-partition).

- **Adding a range while the default partition holds rows, in that range or not:** do not run a bare
  `CREATE TABLE ... PARTITION OF` or `ATTACH`. The first step is a `CHECK` on the default that
  excludes the range, added `NOT VALID`; without a validated one, `ATTACH` scans the whole default
  under `ACCESS EXCLUSIVE`. Then move the rows, validate, attach. Moved rows are hidden from
  readers until the attach, and the deletes fire incoming foreign keys; check both first. See
  [adding a range](references/partition-lifecycle.md#adding-a-range-while-the-default-partition-holds-rows).
- Treat a UUIDv7 as time ordered. Where the meaning matters, keep an explicit business timestamp.
- Partition time-ordered data by `RANGE` on the UUIDv7 id, with a default partition. `HASH`
  spreads every time window across all partitions, so nothing prunes and nothing can be dropped.
- Prune with id bounds generated from time (`id >= min_uuidv7($time)`). Extracting a timestamp
  from the id in a predicate hides the key from the planner.
- Align the partition key, primary key, indexes, constraints, and query predicates so partition
  pruning is observable.
- Add a parent lower bound to a read of a `RANGE (id)` child table by its parent's UUIDv7 id
  (`id >= min_uuidv7(parent time - skew)`) only when both hold: every writer sets the parent column
  at insert, to a parent that already exists, and never re-points it to a newer parent; and nothing
  mints child ids from a historical time (imports, backfills, seeds). Counterexample: articles
  clustered into a story created later are older than their parent, and the bound silently drops
  them. See [parent lower bound](references/partition-lifecycle.md#parent-lower-bound).
- A statement that must read every partition declares that, with a reason, on the statement. Do not
  use a table-wide exemption: it also silences every future query on that table. See
  [cross-partition reads](references/partition-lifecycle.md#declaring-cross-partition-reads).
- Plan creation, retention, migration, and verification as one deployable lifecycle. Include
  rollback and independent-reader compatibility.
- Read [partition lifecycle](references/partition-lifecycle.md) before a schema or retention
  migration.

A consuming repository owns partition intervals, migration tooling, retention policy, and deploy
sequencing.
