# Dispatch, job ids, and repair

Read this when a loop starts jobs, repairs or recomputes what it finds, or ranks or joins the whole set.

Synthetic examples for [bounded iteration](../SKILL.md). `db.query` stands for the consumer's
executor and `config` for its runtime configuration; every cap in SQL is a bound parameter.
`min_uuidv7(timestamptz)` stands for the consumer's helper that returns the smallest UUIDv7 for a
timestamp, like the lower-bound helper in
[performance patterns](../../postgres-node-performance-tuning/references/performance-patterns.md).
Comments on tables and columns are omitted for space.

## One dispatcher per signal

The anti-pattern is one keyset walk over every account with an `OR` of unrelated reasons. No index
serves the `OR`, so every account is read to find the few that need work:

```sql
SELECT a.id
FROM accounts a
WHERE a.id > $1
  AND (a.id < min_uuidv7(now() - $2::interval)
       OR EXISTS (SELECT 1 FROM subscriptions s
                  WHERE s.account_id = a.id AND s.expires_at < now())
       OR EXISTS (SELECT 1 FROM plan_changes c
                  WHERE c.account_id = a.id AND c.id > $3))
ORDER BY a.id
LIMIT $4;
```

Replace it with one dispatcher per signal, each with its own index-served predicate, position, and
schedule. A signal backed by several timestamp columns reads one indexed range per column, joined
with `UNION ALL`, not an `OR` across columns. A window can hold more rows than the cap, so each
dispatcher pages inside it with a composite keyset position, as in the
[high-water-mark window](walking-a-table.md#high-water-mark-window-with-an-overlap).
The age milestones read the accounts range in
[age milestones from the UUIDv7 key](due-work.md#age-milestones-from-the-uuidv7-key).
`$1` is the window end, `$2` and `$3` the position (`last_at`, `last_id`), and `$4` the cap:

```sql
-- age milestones: the accounts range in due-work.md, with `id > $3` as the position and
-- `id < min_uuidv7($1 - milestone)` as the window end

-- subscription expirations: one indexed range per timestamp column, merged by (at, id)
-- (catches only expiries that pass in real time; see the note below)
SELECT at, id, account_id FROM (
  (SELECT expires_at AS at, id, account_id FROM subscriptions
   WHERE (expires_at, id) > ($2, $3) AND expires_at < $1
   ORDER BY expires_at, id LIMIT $4)
  UNION ALL
  (SELECT grace_ends_at AS at, id, account_id FROM subscriptions
   WHERE (grace_ends_at, id) > ($2, $3) AND grace_ends_at < $1
   ORDER BY grace_ends_at, id LIMIT $4)
) either_column
ORDER BY at, id
LIMIT $4;

-- plan changes: a UUIDv7 window, with `last_id` (seeded at the overlap boundary) as the position
SELECT id, account_id FROM plan_changes
WHERE id > $3 AND id < min_uuidv7($1)
ORDER BY id
LIMIT $4;
```

Each dispatcher keeps its window end and position in one cursor table keyed by an enum:

```sql
CREATE TYPE account_recalc_signals AS ENUM ('age_milestone', 'subscription_expiry', 'plan_change');

CREATE TABLE account_recalc_cursors (
  signal account_recalc_signals NOT NULL,
  changes_through_at timestamptz NOT NULL,
  last_at timestamptz NOT NULL,
  last_id uuid NOT NULL DEFAULT '00000000-0000-0000-0000-000000000000',
  CONSTRAINT pk_account_recalc_cursors PRIMARY KEY (signal)
);
```

`changes_through_at` is the window end, fixed when the window opens. Advance `(last_at, last_id)`
after each batch with a compare-and-set. When a batch is short, the window is drained: the next
window opens with a new `changes_through_at`, and its position restarts an overlap before the
previous end. A UUIDv7-keyed signal (`plan_change`) seeds `last_id` with
`min_uuidv7(previous end - overlap)`, never the nil UUID, which would rescan from the start of
the table; a timestamp-keyed signal sets `last_at` to the same boundary with the nil `last_id`.

`expires_at` and `grace_ends_at` are mutable business timestamps, the same trap as using
`occurred_at` as a high-water mark in the
[high-water-mark window](walking-a-table.md#high-water-mark-window-with-an-overlap). A row updated or imported with
an expiry older than the cursor position is never selected, so the dispatcher catches only
expiries that pass in real time. Any write that sets an expiry at or before now, or before the
cursor, enqueues the job directly in the write path or records an immutable change event
(`plan_changes` is one) that a UUIDv7-keyed dispatcher reads.

All of them enqueue the same `recalculateAccount` job with the per-event ids below, so a repeat
read is harmless. Writes that cause a signal, such as recording a plan change, enqueue the job in
the write path. The dispatchers are the backstop for a missed enqueue.

## Queue job ids for deduplication

A queue that deduplicates by job id ignores an add whose id already exists, including a job that is
running or retained after completion. An id keyed only by the entity drops a new trigger:

```ts
// Account A's job is running when A's subscription expires: this second add is ignored.
await queue.add('recalculateAccount', { accountId }, { jobId: `recalc__${accountId}` })
```

Key the id by the entity and the event instead. Re-reading the same event in an overlap gives the
same id, and a new event gets a new id:

```ts
await queue.add(
  'recalculateAccount',
  { accountId, changeId },
  { jobId: `recalc__${accountId}__planChanged__${changeId}` },
)
```

While the job record is retained, each trigger is enqueued at most once; that does not mean it
runs. Deduplication lasts only as long as the record: retention must cover the longest overlap or
replay interval, or a re-read event enqueues again after the record is removed. A requirement that
a trigger take effect exactly once needs a durable event ledger, not job ids. If a job fails for
good and its record is retained, the same id is still claimed, so retrying it needs an explicit
reactivate-or-remove step before the next add.

## Separate stage jobs

A reconciler that runs several stages inside one job shares their fate. One stage's failure
retries all of them, a page budget or error tally passed between stages becomes mutable state
that every stage writes, and no stage can be capped, scheduled, or observed alone.

```ts
// One job, seven stages, one shared budget: a failure in stage 5 reruns stages 1 to 4.
const budget = { pages: 50 }
const errors: Error[] = []
for (const stage of stages) await stage.run(budget, errors)
```

Make each stage its own job instead:

- Each job has its own name, its cursor in job data, its own cap, and its own retry and failure.
- Stages share no mutable budget, tally, error list, or cursor map. The queue's ordering lane and
  concurrency bound the total load, not a counter the stages pass around.
- Independent stages read committed state only and do not enqueue each other. A row committed
  after a stage read its page is picked up on the next tick.
- Sequential phases, such as children before parents in foreign-key order, enqueue the next phase
  after the earlier walk finishes and commits. Its job id is the phase plus the tick the walk
  started on, so a retried finish enqueues the next phase once.

```ts
await queue.add(
  'reconcileParents',
  { cursor: null, startedAt: walkStartedAt },
  { jobId: `reconcile__parents__${walkStartedAt}` },
)
```

## Repair through an existing reconciler

When a side effect after commit is fire-and-forget (a cache fill, a filter add, an enqueue), repair
it in the reconciler that already reads a `changed_through_at` window of recently changed rows. Do
not create a new sweeper. `$1` and `$2` are the position (`changed_at`, `id`), seeded an overlap
before the previous window's end, `$3` the window end fixed when the window opens, and `$4` the cap:

```sql
SELECT id, handle, version
FROM accounts
WHERE (changed_at, id) > ($1, $2) AND changed_at <= $3
ORDER BY changed_at, id
LIMIT $4;
```

Advance the position after each batch with a compare-and-set, and open the next window only after a
short batch, as in the dispatcher cursor table.

```ts
for (const account of await db.query(recentlyChangedAccountsSql, [
  ...position,
  to,
  config.batchSize,
])) {
  // Monotonic: the write compares `version`, so a delayed repair never overwrites a newer value.
  await accountCache.fillIfNotOlder(account.id, account, account.version)
  await addHandle(account.handle) // idempotent; the invalidating helper from membership filters
}
```

Idempotence alone is not enough, because the overlap reads rows twice and a delayed repair can land
after a newer write. Make each repair monotonic: compare an integer `version` that every update
increments (`version = version + 1`) on write, or invalidate the cache entry and let the next read
load the current row. Do not compare `changed_at = now()`: it is the transaction's start time and
is not monotonic across concurrent transactions.

## Membership filters

A membership filter needs every key, but never on a schedule. The write path adds immediately after
commit. A failed add stops trusting the filter, by clearing its ready marker so reads fall back to
the source of truth, and enqueues a rebuild. The job id includes the filter generation: a fixed id
would stay claimed once its record is retained, so a later failure could never enqueue. Each
invalidation bumps the generation, so concurrent enqueues for one failure share an id and a new
failure gets a new one. The reconciler repairs missed adds from its window, and a read that finds
the filter missing enqueues the same rebuild:

```ts
async function enqueueRebuild(generation: number, afterId = 'start'): Promise<void> {
  try {
    const jobId = `rebuildFilter__handles__${generation}__${afterId}`
    await queue.add('rebuildFilter', { generation, afterId }, { jobId })
  } catch (error) {
    logger.warn({ error }, 'could not enqueue the filter rebuild') // best effort
  }
}

export async function addHandle(handle: string): Promise<void> {
  try {
    await handleFilter.add(handle)
  } catch {
    await enqueueRebuild(await handleFilter.invalidate()) // clears ready, bumps the generation
  }
}

export async function hasHandle(handle: string): Promise<boolean> {
  if (!(await handleFilter.isReady())) {
    await enqueueRebuild(await handleFilter.generation())
    return handleExistsInDatabase(handle) // the read falls back even if the enqueue failed
  }
  // Hint only: a negative means "definitely absent" for keys committed before the last
  // successful add or rebuild. A positive may be a false positive, so verify it at the source.
  try {
    if (!(await handleFilter.has(handle))) return false
  } catch {
    await enqueueRebuild(await handleFilter.invalidate()) // a failing filter is not trusted
  }
  return handleExistsInDatabase(handle)
}
```

The add happens after commit, so while it is in flight a committed handle can be missing from a
ready filter. The filter is therefore only a hint for callers that tolerate a just-committed miss,
such as an availability pre-check. Correctness-critical paths, such as a uniqueness check or a
read-your-writes lookup, use the database or its unique constraint and never trust a negative.

The rebuild is an explicit, capped, resumable backfill with a keyset cursor, as in the
[high-water-mark window](walking-a-table.md#high-water-mark-window-with-an-overlap). Each capped page enqueues its continuation with the cursor in the job id
(`rebuildFilter__handles__${generation}__${afterId}`), because a generation-only id would block the
next page of the same generation. Each page checks that its generation is still current before
scanning and again before enqueueing a continuation, and a stale page exits without doing
anything. The rebuild captures its generation when it starts and sets the
ready marker last, by a compare-and-set that succeeds only while that generation is still current
(`markReady(generation)`), so a stale rebuild never overwrites a newer invalidation. Deleted keys and growth past
capacity only cost false positives, so they are an operator's rebuild, not a schedule.

## Global ranking

A result that depends on every row, such as a percentile tier, needs every row's score whatever the
design. Keep one periodic aggregate. `$1` and `$2` are the tier cutoffs:

```sql
WITH per_plan AS (
  SELECT s.channel_id, s.plan_id, count(*) AS subscribers
  FROM subscriptions s
  WHERE s.canceled_at IS NULL
  GROUP BY s.channel_id, s.plan_id
), weighted AS (
  SELECT p.channel_id, sum(p.subscribers * plan.subscriber_weight) AS score
  FROM per_plan p
  JOIN plans plan ON plan.id = p.plan_id
  GROUP BY p.channel_id
), scores AS (
  -- Start from channels so one with no active subscribers scores 0 instead of dropping out.
  SELECT c.id AS channel_id, coalesce(w.score, 0) AS score
  FROM channels c
  LEFT JOIN weighted w ON w.channel_id = c.id
), ranked AS (
  SELECT channel_id, PERCENT_RANK() OVER (ORDER BY score) AS percentile, score
  FROM scores
)
SELECT channel_id,
       CASE WHEN score = 0 THEN 'low'
            WHEN percentile >= $1 THEN 'top'
            WHEN percentile >= $2 THEN 'mid'
            ELSE 'low' END AS tier
FROM ranked;
```

`PERCENT_RANK()` gives tied scores the lowest rank, so a large tie at score 0 stays at percentile 0
instead of reading as a high cumulative fraction, and score 0 is forced into the low tier. Write
back only the changed tiers, in capped keyset batches over the result. Keeping a subscriber
count current on every subscribe and unsubscribe is more total work: it makes one hot `channels`
row take every write, and a plan change fans out to every channel the account follows. It does not
make tiers fresher either, because the percentile still needs every channel's score. Give the one
aggregate pass an EXPLAIN budget at representative size.
