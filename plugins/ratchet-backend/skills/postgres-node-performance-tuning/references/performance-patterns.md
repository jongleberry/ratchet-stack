# Performance patterns

Use pools and release checked-out clients in `finally`, especially for cursors, streams, and COPY.
Route ordinary reads to a replica when its lag is acceptable; [read routing](read-routing.md) lists
the reads that go to the writer. Do not hold a client across unrelated application work.
Avoid advisory locks (see [locks](../../postgres-locking/SKILL.md)), and never hold a
transaction, a connection, or an advisory lock across an external call, including an enqueue
(commit, then enqueue); take
a token lease in a shared store instead, with a TTL, renewal, and compare-and-delete release. Stop work when
renewal fails, and guard any write a stale owner could make with the token.

For large reads, use keyset pagination, cursors, or streams with cancellation and bounded batches.
For writes, prefer set-based batches such as UNNEST or COPY when they preserve validation and error
handling. Do large list diffs and dedupes in the worker as a streaming comparison of sorted
inputs, not as writer-side set operations. Recompute a large tally over an append-only table in a background job that reads a replica, not in
a request or on the primary. Write the result back only when it is fresher than what is stored (a
marker taken from the same snapshot), so a job that finishes late cannot roll back a newer tally.
Accept the lag; a path that needs a fresh count reads the primary. Measure query plans with
representative cardinality before changing an index or query. Adding an index for a measured plan is a default: do not ask
first and do not make it a spec stop condition.

Check query predicates, joins, ordering, and selected columns against index shape. Use EXPLAIN
evidence to confirm planner behavior. Add extended statistics only when observed estimates show a
correlation problem; verify the statistics are collected and used. Partitioning can reduce scanned
data, but it does not replace suitable local indexes or predicates that permit pruning.

## Query shapes

### Simplest query first

A ranked list is a `JOIN` and an `ORDER BY`. A ranked sort joins the
entity to its stored score and orders by it. Filters go in `WHERE`; membership is a keyed `EXISTS`,
join, or subquery; then `ORDER BY` and `LIMIT`.

These need `EXPLAIN ANALYZE` plans, at representative cardinality, showing they beat the simple
query for the same result, not merely the previous version on the base branch: `MATERIALIZED` or
capped candidate CTEs, `UNION`, `GROUP BY` or `DISTINCT` dedupe, `LATERAL` joins and planner
fences, cohort or window ranking, and multi-stage cap-filter-rank pipelines. Never build a
candidate pool for a list read; a dispatcher's capped read walk is in
[bounded-iteration](../../bounded-iteration/references/capped-read-walk.md). A `MATERIALIZED` CTE whose only job is to pin or lock a row (`SELECT ... FOR UPDATE`
or `FOR SHARE` ahead of the write) is never justified by a plan; put the guard in the writing
statement, or take the lock plainly where [locking](../../postgres-locking/SKILL.md) allows one. A walk that stops at an inspected-row cap and returns a short or empty page with a
continuation cursor is fine.

Test existence with `EXISTS`, not `COUNT(*) > 0`. Use correlated `NOT EXISTS` rather than
`NOT IN (SELECT ...)`, whose NULL behavior can silently exclude expected rows. Filter and order
UUIDv7 rows by `id`, not generated `created_at`, so the key's index supports the query.
Read and return tables with explicit columns: no `SELECT *`, `alias.*`, or `RETURNING *`.
A view may use `*` when its reviewed column list is the reader contract.

Use keyset pagination, never `OFFSET`. An optimizer fence is a `MATERIALIZED` CTE, not
`OFFSET 0`. The fence keeps the outer query's filters and ordering away from the CTE's indexes.
The outer query still reads CTE rows on demand and can stop at its `LIMIT`, but when its filters
reject most CTE rows, or it sorts, aggregates or hash-joins them, it reads every row up to the CTE's own
`LIMIT`. Use a `MATERIALIZED` CTE only when it holds the final `LIMIT`, or for a small
viewer-scoped set, and only with plans showing it beats the plain query. Never use it as a
candidate pool before the page `LIMIT`.

A plain CTE or subquery does not compute a column once. PostgreSQL inlines a CTE that is read once, and
copies the column's expression into each place the outer query uses it. When the expression holds
a subquery, such as an `EXISTS` flag, and the outer query uses it more than once, compute it in a
lateral join. The `LIMIT 1` keeps it to one row and one scan, and a `MATERIALIZED` CTE is not needed:

```sql
-- base.is_member is used three times below it, so its EXISTS runs three times per row
WITH base AS (SELECT d.id, d.body, EXISTS (SELECT 1 FROM members m WHERE ...) AS is_member FROM docs d ...)

-- runs once per row: use `m.id IS NOT NULL` wherever the flag is needed
FROM docs d
LEFT JOIN LATERAL (SELECT m.id FROM members m WHERE ... LIMIT 1) m ON TRUE
```

Constrain a partitioned table's partition key, or document the reason for a
cross-partition query. Choose the partition key from dominant access patterns; a hot reader
of `RANGE (id)` needs an id or time bound.

For a `RANGE (id)` child read by parent id, a shared lower-bound helper equivalent to
`id >= min_uuidv7(uuid_extract_timestamp(parent_id) - interval '1 hour')` prunes earlier
partitions; the overlap allows clock skew. It is safe only when every writer sets the parent at
insert to an existing parent, never re-points it to a newer parent, and nothing mints child ids
from a historical time; see
[parent lower bound](../../postgres-partitioning-uuid-v7/references/partition-lifecycle.md#parent-lower-bound).
Rate limits query an actor-keyed table rather than
recipient-keyed fan-out rows. Verify actual pruning with EXPLAIN.

Generic `jongleberry/no-mistakes` checks include `postgres-no-offset`; inspect available rules
and configure reviewed cross-partition exceptions rather than treating a rule as plan evidence.

### Expressions on both sides

An index serves a comparison when one side is a bare indexed column, or an expression an index
was built on, and the other side is known when the inner row is looked up. With an expression
over columns on both sides, neither holds: the planner can only scan the inner table for each
outer row, or hash or merge both inputs in full. A paged read of 100 rows that joins this way
reads the whole inner table 100 times.

```sql
-- every reported row scans all of reports
SELECT rc.id, r.id AS report_id
  FROM review_cases rc
  JOIN reports r
    ON COALESCE(rc.post_id, rc.user_id, rc.feed_item_id)
     = COALESCE(r.post_id, r.user_id, r.feed_item_id);
```

A row that targets one of several foreign keys joins once per key, each branch guarded so a row
matches only through the column it sets, and each served by that column's index:

```sql
/* reviewCases.withReports */
SELECT rc.id, r.id AS report_id
  FROM review_cases rc JOIN reports r ON r.post_id = rc.post_id
 WHERE rc.post_id IS NOT NULL
UNION ALL
SELECT rc.id, r.id
  FROM review_cases rc JOIN reports r ON r.user_id = rc.user_id
 WHERE rc.post_id IS NULL AND rc.user_id IS NOT NULL
   AND r.post_id IS NULL
UNION ALL
SELECT rc.id, r.id
  FROM review_cases rc JOIN reports r ON r.feed_item_id = rc.feed_item_id
 WHERE rc.post_id IS NULL AND rc.user_id IS NULL AND rc.feed_item_id IS NOT NULL
   AND r.post_id IS NULL AND r.user_id IS NULL;
```

- Guard both sides in the `COALESCE` order, so a row on either side with two keys set matches
  only through the one the original expression chose, and no pair is returned twice. When a check
  constraint allows only one key per row on both tables, the outer `IS NOT NULL` guard is enough.
- The rewrite matches only keys of the same kind. The `COALESCE` join also matches a case's
  `post_id` to a report's equal `user_id`. That is a wrong match, not one to keep, and with UUID
  keys from different tables it does not happen.
- Each branch needs an index on its key column of the inner table. PostgreSQL does not create
  one for a foreign key.
- An expression index on the inner side (`CREATE INDEX ... ON reports ((COALESCE(post_id,
  user_id, feed_item_id)))`) also serves the join when the outer side is the same expression. Use
  it when the expression is the entity's real key, and check the plan for an `Index Cond` on it.
- The rule is not about one side only. `lower(u.email) = lower($1)` compares with a parameter, and
  an index on `lower(email)` serves it. A residual condition after an indexed equality on the
  same pair (`ON r.post_id = rc.post_id AND date_trunc('day', r.created_at) = ...`) is a filter on
  the rows the index already found.
- The plan check: each branch shows an `Index Cond` on its key column, with loops times rows near
  the rows returned, not the inner table's size.

## Volatile functions in predicates

`uuidv7(interval)` and `random()` are volatile: PostgreSQL evaluates them for every row, so
`WHERE id >= uuidv7(INTERVAL '-30 days')` is a `Filter`, cannot be an `Index Cond`, and blocks
partition pruning. Compute the bound once per statement and compare against that. A bind
parameter works, as does a stable expression such as `now() - INTERVAL '30 days'` fed to a stable
or immutable bound helper. A stable bound can be an index condition, and a partitioned table
prunes at executor start. Confirm `Index Cond` and `Subplans Removed` in the plan.

```sql
-- evaluated per row
SELECT id FROM events WHERE id >= uuidv7(INTERVAL '-30 days');
-- bound computed once by the caller
SELECT id FROM events WHERE id >= $1;
```

## Function inlining

PostgreSQL inlines a simple scalar SQL function into the calling query, so its body is planned
with the outer query and its predicates can become index conditions. A SQL function whose body
contains a subquery (for example `EXISTS`) is never inlined as a scalar call; a set-returning SQL
function in `FROM` follows a separate inlining path. Functions with `SECURITY DEFINER` or
a `SET` clause, and PL/pgSQL functions, are not inlined either, nor is a body that is not a single
simple expression. When the function is not inlined, the plan shows only `fn_x(col)` in a `Filter`
or output, and none of the queries it runs per row.

```sql
-- not inlined: the EXISTS runs once per orders row
CREATE FUNCTION fn_has_events(order_id uuid) RETURNS boolean
LANGUAGE sql STABLE AS $$ SELECT EXISTS (SELECT 1 FROM events e WHERE e.order_id = $1) $$;
SELECT id FROM orders WHERE fn_has_events(id);
-- plannable: write the semi-join in the query
SELECT o.id FROM orders o WHERE EXISTS (SELECT 1 FROM events e WHERE e.order_id = o.id);
```

Tell from the plan: a function name in `Filter` or output with no matching scan nodes. Count calls
with `SET LOCAL track_functions = 'all'` and `pg_stat_xact_user_functions` in the same transaction;
inlined functions are not counted. See [reading plans](reading-plans.md#opaque-function-calls).
Put per-row logic in the query as a join or `EXISTS`, or keep the function a plain expression.

## Views and entity reads

A plain view is for embedding a whole object. Join or subquery it only to project its entire row as
one JSON value:

```sql
SELECT n.id, to_jsonb(t) AS thing FROM notes n JOIN things_embedded t ON t.id = n.thing_id ...
SELECT n.id, (SELECT to_jsonb(t) FROM things_embedded t WHERE t.id = n.thing_id) AS thing ...
```

Embed a view only when the caller uses the whole object; when it needs a few fields, join the
base table. Reading individual columns from a view (`t.name`), or joining one only to filter or
sort, is a defect. The view computes every column for each row it touches, and the query depends on a shape
built for another reader. Read the base table instead. A materialized view is stored like a
table, so reading, filtering, and sorting its columns is fine.

```sql
-- Wrong: the view is joined only to drop notes whose author is deleted
SELECT n.id, n.body FROM notes n JOIN users_public up ON up.id = n.author_id ...
-- Right: test the base table with the predicate the view applied
SELECT n.id, n.body FROM notes n
WHERE EXISTS (SELECT 1 FROM users u WHERE u.id = n.author_id AND u.deleted_at IS NULL) ...
```

Look up each entity once per statement. A second join or scalar subquery for another field of the same row repeats the lookup for every
row of the result. Through a view it repeats the view's own joins and subqueries too: two
correlated subqueries into two user views on a 101-row page can make several hundred index
probes where one join makes about one read per author.

```sql
-- Wrong: two lookups of one author, each reading a column through a view
SELECT n.id,
  (SELECT username FROM users_embedded WHERE id = n.author_id) AS author_username,
  (SELECT display_name FROM users_public WHERE id = n.author_id) AS author_display_name
FROM notes n ...

-- Right: one join to the base table, its predicate, and the derived field from a helper
SELECT n.id, author.username AS author_username,
  ${verifiedDisplayName('author')} AS author_display_name
FROM notes n
LEFT JOIN users author ON author.id = n.author_id AND author.deleted_at IS NULL ...
```

Apply the predicates the view applies, such as `deleted_at IS NULL`, in the join. When more than
one query needs the same predicate, share it through a helper as well, so a new state such as a
suspended account is added in one place. A view that enforces access, such as a
`security_barrier` view or one that hides columns or rows the caller may not read, is the
exception: read through it. When the field is derived, such as a display name shown only once the user is verified, put its
expression in one code helper that takes the row's alias and returns the SQL fragment:

```ts
const verifiedDisplayName = (alias: string) =>
  sql`CASE WHEN ${alias}.verified_at IS NOT NULL THEN ${alias}.display_name END`
```

Every query that needs the field calls the helper, so a change to the rule changes them all. A
copy of the expression in each query drifts; a database function hides the expression from the
planner and needs a migration to change; a view column brings back the view. Where views are
built in code, build them from the same helpers.

## Reading views by key

PostgreSQL expands a view into the calling query, and a simple view lets the outer filter push
down into its base tables. A `UNION ALL` of simple branches still flattens, but only when every
branch returns the same column types; a branch that needs an implicit cast, such as `numeric` to
`real`, keeps it a subquery, so cast that column in the branch. A view that cannot be flattened
(aggregation, `DISTINCT`, `LIMIT`, a plain `UNION` or other set operation, a top-level `WITH`,
window functions, volatile target-list expressions, a security barrier) is built before a filter
on a value it derives (such as an aggregate) applies, and before a sort, page, or count over its
output. Pull-up and pushdown are separate: a restriction such as `WHERE id = $1` on a column every
branch passes through can still be pushed into each branch of a set operation, but a join clause
cannot. A restriction on a grouping column can still be pushed below an aggregate,
so let the plan decide. Confirm from the
plan (large `Actual Rows` and `Actual Loops` inside the view's nodes), then choose the ids from the
base tables first and embed the view's row by its key in a correlated scalar subquery, so the page
restriction reaches inside the view (a plain `LATERAL` that selects from the view, with no
`LIMIT`, `ORDER BY`, or `DISTINCT` of its own, is pulled up into a join and does not).
Reach for this only after the plan shows the simple query builds the whole view, and keep it only
if its plan beats the simple query. This works for an aggregate or `GROUP BY` view whose key is
a grouping column; a `LIMIT` in the view blocks pushdown of any qual, so rewrite that view's query
against the base tables instead. A plain join to the page is a join clause, not a restriction
inside the view, so the planner can still build the whole aggregate first.

```sql
-- order_summaries aggregates events, so event_count is built for every order, then filtered
SELECT * FROM order_summaries WHERE event_count > 3 ORDER BY id LIMIT 50;
-- choose ids from base tables with an equivalent predicate, then read the view by key
WITH page AS (
  SELECT o.id FROM orders o
  WHERE (SELECT count(*) FROM events e WHERE e.order_id = o.id) > 3
  ORDER BY o.id LIMIT 50
)
SELECT page.id,
  (SELECT to_jsonb(s) FROM order_summaries s WHERE s.id = page.id) AS summary
FROM page
ORDER BY page.id;
```

A view inside a correlated scalar subquery runs once per outer row: a scalar subquery is never
hashed, and a `LIMIT 1` does not change that. An uncorrelated one runs once, as an InitPlan. An `EXISTS` over a view under an `OR` can instead run as a hashed
subplan, which builds the whole view once. Either way, choose the ids from base tables first.

A restriction on a view's own column reaches the base tables through flattenable joins, below a
`GROUP BY` on a grouping column, and into the arms of a `UNION`, whether it is a literal or the
outer key in a correlated scalar subquery. The key does not reach them when a join clause meets an
aggregate or set-operation view, including a plain `LATERAL` that selects from the view (the
planner pulls it up into a join), nor into a `MATERIALIZED` CTE or a CTE read more than once (a
CTE read once is inlined). Those build the aggregate over every row. A `LATERAL` the planner
cannot pull up runs once per outer row with the key inside: one with its own `LIMIT`, `ORDER BY`,
or `DISTINCT`, or one whose own subquery aggregates the base table by the key. Confirm with
`EXPLAIN (ANALYZE)`: the base table should show the key in an `Index Cond`, not a scan of all its
rows under a `HashAggregate`.

```sql
-- Wrong: thread_summaries LEFT JOINs reply_counts (GROUP BY thread_id); the join clause does not
-- carry the key into the aggregate, so replies is aggregated in full (HashAggregate, every row)
SELECT n.id, s.replies
FROM notes n JOIN thread_summaries s ON s.id = n.thread_id WHERE n.team_id = $1 ...
-- Right: a correlated scalar subquery (replies runs as an index scan, one loop per note) ...
SELECT n.id, (SELECT to_jsonb(s) FROM thread_summaries s WHERE s.id = n.thread_id) AS thread
FROM notes n WHERE n.team_id = $1 ...
-- ... or read the base tables by the key
SELECT n.id, t.title, c.replies
FROM notes n
JOIN threads t ON t.id = n.thread_id
LEFT JOIN LATERAL (
  SELECT count(*) AS replies FROM replies r WHERE r.thread_id = n.thread_id
) c ON true
WHERE n.team_id = $1 ...
```

Filter and sort on indexed base-table columns, and read the view only to embed its whole row.
Confirm in the plan that the view's inner nodes run with `Actual Loops` equal to the page size and
read only that page's rows.

Changing a materialized view's query is a drop and a create, because `CREATE OR REPLACE` does not
exist for a materialized view and `ALTER MATERIALIZED VIEW` cannot change the query. In one
migration, drop the view (add `CASCADE`, or drop the dependent views first, since the drop fails
while anything depends on it), create it again with the new query, and recreate its indexes, the
dependents, and the grants the drop removed (record them before the drop). `CREATE MATERIALIZED
VIEW` populates the view unless it says `WITH NO DATA`; if it does, `REFRESH MATERIALIZED VIEW` in
the same migration, because an unpopulated view cannot be queried. The drop takes an `ACCESS
EXCLUSIVE` lock held until the migration commits, so readers wait for the whole rebuild; plan for
that time, or build the new view under another name and swap it in a short transaction. Dependent
views stay bound to the old view by OID, so that transaction also recreates or repoints them, and
the old view is dropped afterward.

## Round trips

Sequential queries can add network round trips when the client waits between statements, and planning
can add latency when PostgreSQL does not reuse a prepared plan; count round trips per request before
tuning individual statements.

Load a parent and the viewer's relation to it in one query: join the membership row, or use a
lateral subquery, rather than reading the parent and then the relation. When the parent is served
from a shared cache, read the viewer's relation separately instead, so the cached entry stays the
same for every viewer (`http-api-design`, "Reads on the request path").

`Promise.all` over statements on one transaction client is still serial, because one connection
runs one statement at a time. Merge them instead: CTEs, `UNNEST`, or one multi-row statement.

Write the batch implementation first, as in
batch first (`ratchet-code:typescript-authoring`): it takes an array
of keys and returns a keyed map, with no parallel per-item SQL path, for lookups and mutations
alike. The batch must give a one-item array the
same atomicity, partial-failure, ordering, duplicate-key, and result-shape semantics as the single
call; if it doesn't, fix the batch rather than keep a per-item path. Call the batch from loops, `.map`
callbacks, and `Promise.all` fan-outs. `no-await-in-loop` misses a helper that queries internally
and `Promise.all(items.map(helper))`; review those call sites by hand.

Overlap independent cache and PostgreSQL reads with `Promise.all`, such as a rate-limiter check
alongside the user fetch.

### Rows passed through a chain

Passing rows through a chain of steps does not make their queries dependent. Each step below takes
the rows the step before it returned and adds a field, so the chain reads as a dependency, but
every query needs only the ids the first read returned:

```ts
// Wrong: three trips in a row
const withLabels = await attachLabels(tickets)
const withAssignees = await attachAssignees(withLabels)
const withSla = await attachSla(withAssignees)

// Right: start them together, then merge by ticket id
const [labels, assignees, slas] = await Promise.all([
  labelsByTicket(ids),
  assigneesByTicket(ids),
  slaByTicket(ids),
])
```

Helpers that take rows and return them with a field added can still start together: call each with
the original rows, then merge the added fields by id.

For each step, open the function and check which fields its query reads. If the original rows
already have them, start that query with the others and merge the results after. A step waits only
when its query reads a field an earlier step added; then treat that pair as
[one query feeding the next](#one-query-feeds-the-next), and leave the rest together.

Each query that runs at the same time takes its own pool connection, so keep the number per request
small and fixed, and count it in the pool budget. On one transaction client the statements still
run one at a time: merge them into fewer statements, or leave them in order.

### One query feeds the next

If one query's result only feeds the next query, do it in one statement: a join, a CTE, `LATERAL`,
or a bounded `WITH RECURSIVE`. PostgreSQL can follow the dependency itself, so "it needs the
previous result" does not justify another trip. Do not walk a tree or graph with a query per level,
in a loop or in a function that calls itself: the trips grow with the depth of the data.

```sql
/* folders.listSubtree */
WITH RECURSIVE subtree AS (
  SELECT id, parent_id, name, 0 AS depth FROM folders WHERE id = $1
  UNION ALL
  SELECT f.id, f.parent_id, f.name, s.depth + 1
  FROM subtree s JOIN folders f ON f.parent_id = s.id
  WHERE s.depth < $2
)
SELECT id, parent_id, name, depth FROM subtree LIMIT $3;
```

Bound the depth and the rows, index the column the walk joins on, and add a `CYCLE` clause when the
data can loop. A per-level sort or cap goes inside the statement too.

A second trip is right only when something outside the statement must happen in between, or a
measured plan shows the single statement is worse than the trips together:

- a background sweep whose batches commit separately;
- keyset paging that bounds memory or page size;
- a lock taken first, then the read it protects. The later statement gets a new snapshot at `READ
  COMMITTED`; folded into the locking statement, the read can predate the lock wait. Never reorder
  or parallelize the two;
- a call to another service, or work PostgreSQL cannot do, between the queries;
- a parent read from a cache, with only the rest read from PostgreSQL.

This comparison is between one statement and several trips.
[Simplest query first](#simplest-query-first) still picks the shape of that one statement, and a
join comes before a CTE or `LATERAL`.

Suppress the sequential-await lint only for a case in that list or a measured plan, and name the
case or the measurement in the comment.
"Depends on the previous result" is not one, and neither is "each step takes the rows of the one before". Audit every added suppression. A listed lock still
has to pass the lock rule in [locking](../../postgres-locking/SKILL.md); one that fails it is deleted.

Correctness comes before round trips. Before folding a statement away, state the guarantee it
gave (what it locked, which snapshot it read) and reject the fold if that weakens. An `EXISTS`
inside a `FOR UPDATE` statement reads a snapshot taken before the lock wait, so it can be stale.

Run a symmetric check, such as "is either party blocking the other", as one query with an `OR`
or both-direction predicate, not twice with the arguments swapped.
