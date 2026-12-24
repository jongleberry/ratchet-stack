---
name: bounded-iteration
description: You must load this before you answer or act when writing or reviewing a sweep, scheduled job, reconciler, cleanup, dispatcher, backfill, or export - any loop that reads rows. Covers bounding the rows each run reads, sweeps that re-select their own writes, and effects that repeat on every run.
---

# Bounded iteration

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules are for code that runs against production data, including a one-off backfill. A
test, a fixture, or a seed on a disposable database may read, delete, or loop over every row.

A run's cost is the rows it reads and the work it starts, not the memory it holds. Read
[sweep patterns](references/sweep-patterns.md) for worked SQL and loop shapes. List endpoints,
feeds, and pagination are in [list-reads](../list-reads/SKILL.md).

1. **Choose work, not entities.** Read only rows that need work, through a predicate an index
   serves: a work-item or dirty-marker row, a parent id, a due timestamp with a partial index, or a
   time or UUIDv7 window past a high-water mark. Column-to-column comparisons, `OR` of unrelated
   conditions, and `EXISTS` as the only condition are not filters. Eligibility belongs in the
   `WHERE`, not in a filter after the read, which pays for rows it then skips.
   Base a sweep on `updated_at` only if the sweep controls all of `updated_at`'s inputs, or doing
   the work twice is no harm. A trigger sets `updated_at` on any update to the row, so every other
   writer moves it. A table only for post moderations can be swept by `updated_at`; posts cannot.
   Twice is no harm for an aggregation such as a vote tally, because it makes no external API
   calls, needs no locks or transactions and has no potential conflicts, and already runs with
   per-entity concurrency. A per-row threshold becomes one bucket per distinct value, comparing the
   stored fact with a bound, never with another column; `timestamptz + interval` is not immutable,
   so it cannot be indexed. See [per-row
   interval](references/sweep-patterns.md#per-row-interval-one-bucket-per-threshold) and [age
   milestones](references/sweep-patterns.md#age-milestones-from-the-uuidv7-key).
2. **Cap every run.** Every loop has a per-run cap (batches, rows, or a deadline), reports whether
   work remains, and resumes from a persisted position. Never loop until empty, and never default
   a cap to infinity.
3. **Bound every statement.** A SELECT, UPDATE, or DELETE that can touch many rows has a `LIMIT`.
   For writes the `LIMIT` goes in a CTE. A list read has no candidate cap. A dispatcher whose
   output order does not matter may cap the rows it reads, apply eligibility from other tables
   outside that cap, and save the last row it consumed as its position ([capped read walk](references/capped-read-walk.md)).
   **A sweep takes no locks.** Do not lock the candidate rows it selected or its cursor row. Write
   a page in one statement that re-checks eligibility on its own target:
   `DELETE FROM t WHERE id IN (SELECT id FROM t WHERE <eligible> ORDER BY id LIMIT $1) AND <still
   eligible> RETURNING id`. The inner select carries the same eligibility test; a looser one fills
   pages with rows the write skips, each run ends on them, and the sweep never gets past them.
   A row that stopped being eligible after the read is left alone, and overlapping runs repeat
   work at worst. Count the rows it returned: a full page means run again, and a short or empty
   page ends the run. A row another writer changed first can end a run early; the next run picks
   up the rest. Never read or lock an extra row to learn whether more remains; that is a list's
   next-page check ([list-reads](../list-reads/SKILL.md)). Use two statements only when code must
   inspect the rows between them, and then the write repeats the test:
   `DELETE ... WHERE id = ANY($1) AND <still eligible>`. Before writing or approving a sweep that
   deletes, read what each deleted row sets off: an `ON DELETE CASCADE`, an `AFTER DELETE`
   trigger, a counter it keeps. Each runs per row inside the statement, so it can lock other rows
   or multiply the page; size the page for it, or say why it is safe. When eligibility depends on
   another row, such as a hold on the parent, put that guard in the write as well;
   `postgres-locking` says when such a guard needs a lock. `FOR UPDATE SKIP LOCKED` is only for a
   work-item claim, where two workers must not do the same non-idempotent work.
   ([postgres-locking](../postgres-locking/SKILL.md))
4. **A stream is not a bound.** A cursor or stream bounds memory, not work, and holds its
   connection until closed. Cap the rows streamed per run; enqueue or call out after closing it.
5. **Resume without restarting.** Keep a keyset position on the UUIDv7 key or a `(time, id)`
   position on a time only the database sets and that only moves forward (`<verb>_through_at`;
   see [sweep patterns](references/sweep-patterns.md#high-water-mark-window-with-an-overlap)), fix the sweep's end when it starts, and rescan an overlap
   when insert order differs from commit order. A run's position belongs to that run: keep it in
   the job's data and pass it to the job that continues the run. No two runs then write the same
   position, and overlapping runs repeat work at worst. A stored cursor that runs share is only
   for a position that must commit in the same transaction as domain rows. It follows
   [table shapes](../postgres-schema-design/references/table-shapes.md) and advances with a
   compare-and-set on the value the batch started from, never an unconditional write, so an
   overlapping or stale run cannot move it backward. Asked to fix a race on a shared cursor that does
   not need to be shared, including by a review finding that names a guard, move the position into the
   job's data instead of adding the guard: that removes the race, and a guard only survives it. When
   the person asks for the compare-and-set themselves, or has decided to keep the cursor, add it.
   Tell them that overlapping runs still repeat work, that a stale run's compare can match again
   after the cursor resets and move the next sweep past rows that then wait for a later one, and
   that you would move the position into the job's data. A sweep that keeps any persisted cursor says
   why a predicate the processed row leaves, as in rule 16, does not work.
6. **Runs that must not overlap do not start.** The starter checks the queue for a run in
   progress and does nothing when it finds one. The check counts neither itself nor another
   starter, so two that start together cannot both stand down. Read
   [overlapping runs](references/overlapping-runs.md) before writing or reviewing either side.
7. **No unbounded fan-out.** Use `Promise.all` only over a bounded result, with bounded
   concurrency.
8. **Tunables are runtime configuration.** Batch sizes, page sizes, caps, and windows come from the
   consumer's runtime configuration with a validated default and a hard maximum, and are bound as
   SQL parameters. `LIMIT 1` and an external API's page maximum are contracts, not tunables.
9. **One dispatcher per signal.** Split an `OR` of unrelated reasons into one dispatcher per
   reason, each with its own index-served predicate, position, and schedule, all enqueuing the same
   idempotent job. Writes that cause a signal enqueue directly; the sweep is the backstop. See
   [one dispatcher per signal](references/sweep-patterns.md#one-dispatcher-per-signal).
10. **Deduplicate jobs by entity and triggering event.** A job id keyed only by the entity drops a
    new trigger while the last job runs or is retained. Key it by entity and event; dedup lasts
    only while the record is retained, and a failed retained job still claims its id. See
    [queue job ids](references/sweep-patterns.md#queue-job-ids-for-deduplication).
11. **Repair through an existing reconciler.** Repeat a fire-and-forget side effect (cache fill,
    filter add, enqueue) idempotently from the reconciler that already sweeps recently changed
    rows. Do not add a sweeper. See
    [repair](references/sweep-patterns.md#repair-through-an-existing-reconciler).
12. **Membership filters are never rebuilt on a schedule.** Add on write, rebuild in full only on
    an operator action or a detected failure, and stop trusting the filter after a failed add.
    Deleted keys and growth only cost false positives. See
    [membership filters](references/sweep-patterns.md#membership-filters).
13. **Global rankings stay one periodic aggregate.** A result over every row needs every score;
    incremental per-row inputs move the cost to every write without freshening the ranking. Give
    the pass an EXPLAIN budget. See [global ranking](references/sweep-patterns.md#global-ranking).
14. **External listings carry the provider's continuation token.** Cap pages per run and enqueue a
    continuation with the token; restarting at page one lets failing front items starve the rest.
    See [external listing](references/sweep-patterns.md#external-listing-with-a-continuation-token).
15. **Each stage is its own job.** A reconciler with several sweeps, stages, or phases enqueues one
    job per stage, with its own name, cursor in job data, cap, retry, and failure. Stages share no
    mutable budget, tally, error list, or cursor map; the queue's lane and concurrency bound the
    total load. Independent stages read committed state and do not chain. Ordered phases enqueue
    the next phase after commit. See
    [separate stage jobs](references/sweep-patterns.md#separate-stage-jobs).
16. **A sweep converges.** It finds its work in database rows, never in a queue's failed jobs
    ([job-queues](../job-queues/SKILL.md)). It never writes a row back into its own selection, such as
    bumping the `updated_at` it selects by, unless that write is a lease; otherwise each run
    creates the next run's work and the sweep never ends. Read the table's triggers in the
    migrations before judging a sweep, and say what they do instead of asking the author to check.
    Skipping unchanged rows in the write (`IS DISTINCT FROM`), or narrowing the trigger, stops the
    loop but is not the fix: the sweep still selects by a time other writers set, so an edit that
    commits late is missed, and an effect that fails after the write is never retried. Ask for a
    marker the edit sets and the sweep clears once the work is done, or for no sweep at all.
    A write that takes a row out of the selection, such as setting `processed_at` on rows selected
    by `processed_at IS NULL`, is the point. A recovery sweep should use its own columns: it finds
    stalled rows by a column the worker writes, such as a heartbeat, and marks the rows it enqueues
    in a column of its own. An event is a per-column field, such as `enqueued_at` or
    `completed_at`, or a row in a history table ([table
    shapes](../postgres-schema-design/references/table-shapes.md)). The mark makes the row
    ineligible until it stalls again, and no other writer can hide a stalled row. `updated_at` is
    not ruled out where the sweep controls all of its inputs (rule 1). Rule 1's no-harm exception
    does not apply here, because another writer can hide a stalled row. Replay only idempotent
    "ensure" effects: an on-create effect, such as a notification or a charge, repeats on every
    run. Test it: once no eligible rows remain, another run writes nothing and creates no new job
    (a repeated idempotent enqueue is not new work). Recurring work that is unconditional by
    design, such as a scheduled materialized-view refresh, is exempt.
17. **A failed row leaves the front.** A sweep that selects oldest first selects a failing row
    again first on every run, and once a batch's worth of rows fail for good nothing behind them
    runs. On failure, or a skip, lost claim, or throw, push its due time back with backoff and
    select only due rows. When the intervals come from configuration, store the success and
    failure times instead, and compute due-ness in the query, one lane per state, so a config
    change needs no backfill. Count toward retirement only a rejection a retry cannot fix; a
    timeout, 5xx, or 429 backs off uncounted. After a set number of counted rejections, mark it
    failed so it leaves the selection. See [failed rows](references/sweep-patterns.md#a-failed-row-leaves-the-front).
18. **Verify with a plan.** EXPLAIN at representative cardinality shows no Seq Scan on an
    unbounded table, and an index that supplies the `ORDER BY`, so the scan stops at the
    `LIMIT` instead of reading and sorting every match. Compare rows read with rows returned.

For work-item, lease, and cursor tables, read [postgres-schema-design](../postgres-schema-design/SKILL.md).
For query shape and streaming, read [performance patterns](../postgres-node-performance-tuning/references/performance-patterns.md); for UUIDv7 windows and pruning, [UUIDv7 partitioning](../postgres-partitioning-uuid-v7/SKILL.md).
A consuming repository owns run caps, tunable names and ceilings, schedules, and enforcement.
