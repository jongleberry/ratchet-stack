---
name: postgres-node-performance-tuning
description: You must load this before you answer or act when writing or reviewing a SQL query or data-access function, adding a query with a new filter or sort, reading a query plan, fixing a slow query, or changing a view or materialized view. Write, measure, and improve PostgreSQL queries in Node.js services - query shape, indexes, EXPLAIN plans, round trips, transactions, and pooling.
---

# PostgreSQL and Node.js performance

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules are for queries that run in production. A query in a test or a fixture, or in a
seed for a disposable database, needs no index, plan, or operation-name comment, and a test may
run its own `BEGIN` and `ROLLBACK` or hold a second client to stage a race. The pool budget
still counts test workers.

Measure the query plan and the workload shape before changing code.

Use the simplest query. Start with filters in `WHERE`, keyed `EXISTS`, joins or
subqueries, `ORDER BY`, and `LIMIT`. A complex shape stays only with `EXPLAIN ANALYZE` plans showing
it beats that simple query, not merely the previous version; see
[simplest query first](references/performance-patterns.md#simplest-query-first).

- Select only the required columns: no `SELECT *`, `alias.*`, or `RETURNING *`. A new column then
  cannot change a result shape or widen a row by accident.
- A view is read for whole rows by key; one or two columns come from the base table. Join or
  subquery a plain view only to embed its whole row as one JSON value (`to_jsonb(v)`), and only
  when the caller uses the whole object. Reading one of its columns, or joining it only
  to filter or sort, is a defect; a materialized view is stored like a table and is read like
  one. Join the base table with the predicates it needs (such as `deleted_at IS NULL`), and
  compute a derived field with a shared SQL-fragment helper that takes the row's alias, not a copied expression, a view
  column, or a database function. Look up each entity once per statement and take every field
  from that one join. To read an aggregate or `UNION` view by key, use a correlated scalar
  subquery or the base tables: a join or plain `LATERAL` to it, or a `MATERIALIZED` CTE, builds
  it in full, so confirm with `EXPLAIN`. A
  materialized view's query changes by drop and create, never `CREATE OR REPLACE`. A view that
  enforces access is the exception: read through it. See
  [views and entity reads](references/performance-patterns.md#views-and-entity-reads) and
  [reading views by key](references/performance-patterns.md#reading-views-by-key).
- A new query shape (a new filter, join key, or sort) gets its index in the same change. Check
  the plan at representative cardinality, add the index it needs, and do not wait to be asked. An
  unindexed shape works in tests and fails at production row counts. When the shape filters or
  sorts on a JSON path, the field belongs in a column, not a path index: see
  [JSON or columns](../postgres-schema-design/references/json-or-columns.md).
- Do not compare an expression over columns with an expression over another relation's columns,
  in a join, a correlated subquery, or a `LATERAL` predicate: `COALESCE(a.x, a.y) =
  COALESCE(b.x, b.y)`, a cast, a function, `CASE`, or arithmetic on both sides. Unless the inner
  table has an index on that same expression, and the plan shows it as an `Index Cond`, every
  outer row scans the inner table. Compare bare columns; for a target that is one of several
  foreign keys, write one guarded `UNION ALL` branch per column; see
  [expressions on both sides](references/performance-patterns.md#expressions-on-both-sides).
- A partial index that repeats another's keys with one more predicate needs a plan showing the
  query uses it and is slower without it. Each such twin is paid for on every write.
- An index change rechecks the plan of every query that depends on that index's predicate, join,
  ordering, or selected columns, not only the query being fixed. A changed or dropped index can
  turn a neighbor's plan into a scan. Find those queries by searching the query builders
  separately from where queries execute, and include callers that reach a builder through helper
  functions; a search of call sites alone misses a query assembled elsewhere.
- Start every statement with an operation-name comment, such as `/* invoices.listByAccount */`, so
  a slow-query log or `pg_stat_activity` row names its call site.
- Write that comment as a literal in each statement. A shared query helper that takes the name
  as an argument (`/* ${label} */`) takes the names out of the SQL, so a search for a name from
  the slow-query log, or a static check keyed on it, no longer finds the statement. To remove
  duplication, share the column list or a fragment and keep one literal statement per operation.
- Run transactions through one helper, and run a single read without one, on the pool.
  `node-postgres-transactions` owns when to open one and how, including a client borrowed inside a
  caller's transaction.
- An `INSERT` on a path that can be retried (a job, a webhook, a client retry) is idempotent with
  `ON CONFLICT`. A get-or-create on a lookup table reads first and inserts only on a miss: nearly
  every call finds the row, and an identity or sequence default is evaluated before the conflict
  check, so every conflicting insert burns a sequence value.
- Do not check with a `SELECT` what the write's own `WHERE` or `EXISTS` can guard. The pre-check
  is a second round trip, and its answer can be stale by the time the write runs.
- Bind a constant the code defines, such as a policy revision or a version, as a parameter. A
  copy of its literal in SQL keeps the old value when the constant changes.
- Build an authorization or eligibility predicate in one place, as a shared SQL fragment. Copies
  in several queries drift, and the one that was missed is an access bug.
- Bound each result set, and cap the rows each run reads, as in
  [bounded iteration](../bounded-iteration/SKILL.md), which owns LIMITs and streams. Pagination
  is in [list reads](../list-reads/SKILL.md).
- Give a batch of writes in one transaction a limit on its rows, so a large input becomes
  several short transactions instead of one long one. The limit is a tunable, not a value this
  skill sets.
- Keep connection-pool usage bounded. Pool maxima are ceilings, so the worst case is their sum per
  process times every process and test worker, and it must fit the server's `max_connections`.
  How long each caller holds a connection sets a pool's steady capacity: ten 5 ms queries in a
  2 s job hold one for 50 ms, so 8 connections serve about 320 such jobs running at once, but only
  8 jobs that hold one for their whole run. A burst above that capacity still queues for a
  checkout.
  - Borrow a connection per query or per short transaction. Hold a client across statements only
    inside one short transaction, and never across an external call such as an enqueue or HTTP.
  - Never check out a second connection from a pool while holding one from it, as when a
    module-level query helper runs inside a transaction body. Under load every holder waits for a
    connection none will release, or the server ends the idle transaction. Pass the client in.
  - A session temp table pins its connection for as long as the table is used. Pass the set as
    arrays through `unnest`, or run one keyset statement per batch; keep a temp table inside one
    short transaction.
  - Raising the pool maximum does not cure starvation from held connections; it only moves the
    limit closer to `max_connections`. Shorten the holds.
  - Watch the pool's waiting count. Sustained waits come before checkout timeouts.
- Validate a query change at representative cardinality. Watch latency, memory, lock time, and
  connection pressure together.
- Cut round trips without weakening correctness: fold dependent reads, batch per-item lookups, and
  overlap independent reads. When one query's result only feeds the next query, write one statement
  (a join, a CTE, `LATERAL`, or a bounded `WITH RECURSIVE`); do not walk a tree with a query per
  level. That dependency does not justify another trip or a suppressed sequential-await lint. A
  lock, a separate commit, an external call between the queries, or a measured plan does. One statement per batch also holds when the per-item query sits
  behind a callback, a loader, or a hook called for each row; see
  [round trips](references/performance-patterns.md#round-trips).
- Start lookups that add fields to the same rows together, in one `Promise.all`, and merge the
  results by id. `attachB(await attachA(rows))` is not a dependency when B's query reads only
  fields the original rows had. This holds for new code too, even when the function beside it
  chains its lookups. A step waits only for a field an earlier step added. Each query takes its
  own pool connection, so keep their number small and fixed; one transaction client still runs
  them one at a time. See
  [rows passed through a chain](references/performance-patterns.md#rows-passed-through-a-chain).
- Send a read to a replica only when an old answer does no harm. These go to the primary, though none
  looks like read-after-write: filling a cache that writes evict, finding which keys to evict, a
  check that can refuse a write, the row behind a unique violation, an access check, and work state
  such as a lease or a cursor. Keep the lists and searches around them on the replica. Read
  [read routing](references/read-routing.md) before choosing a pool or moving a read.
- Serve a prefix autocomplete with a btree in the `"C"` collation, and a vector search with the
  vector index's k-nearest walk and a tunable k; see
  [search indexes](references/search-indexes.md).
- Read the plan for hidden per-row work before trusting a change, and judge a failing plan test
  by the work the plan does, not its shape; see [reading plans](references/reading-plans.md).
- Read [performance patterns](references/performance-patterns.md) before changing a high-volume
  path.

A consuming repository owns schema ownership, operational thresholds, pooling configuration, and
rollout.
