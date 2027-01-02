# Walking a table in batches

Read this when a loop moves through rows by position, in batches, or through an external list.

Synthetic examples for [bounded iteration](../SKILL.md). `db.query` stands for the consumer's
executor and `config` for its runtime configuration; every cap in SQL is a bound parameter.
`min_uuidv7(timestamptz)` stands for the consumer's helper that returns the smallest UUIDv7 for a
timestamp, like the lower-bound helper in
[performance patterns](../../postgres-node-performance-tuning/references/performance-patterns.md).
Comments on tables and columns are omitted for space.

## High-water-mark window with an overlap

Prefer keeping the position and the sweep's fixed end in job data for a single-writer continuation.
Use a persisted cursor table only when the position must be transactional with domain rows, as
here.

An export reads `invoices` added since the last sweep. The cursor row holds the position and the
sweep's fixed end, and the job seeds its own row:

```sql
CREATE TABLE invoice_export_cursors (
  is_singleton boolean NOT NULL DEFAULT true,
  cursor_invoice_id uuid,
  sweep_upper_bound_invoice_id uuid,
  CONSTRAINT pk_invoice_export_cursors PRIMARY KEY (is_singleton),
  CONSTRAINT ck_invoice_export_cursors__singleton CHECK (is_singleton)
);

INSERT INTO invoice_export_cursors DEFAULT VALUES ON CONFLICT DO NOTHING;
```

A UUIDv7 is assigned at insert, not commit, so a row below the last sweep's end can commit after
that sweep passed it. A new sweep starts an overlap before the previous end and fixes its own end
now, only when the previous sweep reached its end. `$1` is the overlap, and NULL means the start,
so the first sweep begins at the start. The overlap must exceed the longest insert-to-commit
delay, which the consumer enforces, for example with a transaction timeout; a row that commits
after the overlap has passed is missed for good. Work that cannot tolerate a miss writes a
work-item row in the same transaction instead:

```sql
UPDATE invoice_export_cursors
SET cursor_invoice_id =
      min_uuidv7(uuid_extract_timestamp(sweep_upper_bound_invoice_id) - $1::interval),
    sweep_upper_bound_invoice_id = min_uuidv7(now())
WHERE is_singleton
  AND cursor_invoice_id IS NOT DISTINCT FROM sweep_upper_bound_invoice_id;
```

Each batch moves strictly forward inside the sweep, where `$1` is the cursor (the nil UUID for the
start), `$2` the sweep's end, and `$3` the batch size:

```sql
SELECT id, account_id, total_cents
FROM invoices
WHERE id > $1 AND id <= $2
ORDER BY id
LIMIT $3;
```

Persist the last `id` as the cursor after each batch with a compare-and-set, so a stale or
overlapping worker cannot move the position backward or into another sweep. `$1` is the new
position, `$2` the cursor this batch started from (NULL at the start), and `$3` the sweep's end.
Zero updated rows means another worker moved on, so the run stops:

```sql
UPDATE invoice_export_cursors
SET cursor_invoice_id = $1
WHERE is_singleton
  AND cursor_invoice_id IS NOT DISTINCT FROM $2::uuid
  AND sweep_upper_bound_invoice_id = $3;
```

A short batch ends the sweep: set the cursor to the sweep's end the same way, and the next run
starts a new sweep. Rows in the overlap are read twice, so the export must be idempotent.

A time position works the same way on a column the database sets at insert, such as
`received_at timestamptz NOT NULL DEFAULT clock_timestamp()`, with the same overlap rule. Never use a business
time such as `occurred_at`: a late-arriving row carries an old timestamp and falls behind every
later window. Avoid `now()` too, because it records the transaction's start, not the insert. Fix the window's end when the window opens, keep a composite `(time, id)` keyset
position inside it, and read
`WHERE (received_at, id) > ($1, $2) AND received_at <= $3 ORDER BY received_at, id`, where `$3` is
the window's end. Rows that share a timestamp are neither skipped nor repeated, and new arrivals
wait for the next window. Advance `<verb>_through_at` to the window's end only after the window is
drained, and start the next window an overlap earlier.

The column may also change after insert, as in a dispatcher that walks oldest first by
`(last_fetched_at, id)`, when two things hold. Only the database writes it, from the clock, so it
moves only forward; and the run's due cutoff is fixed when the run starts. A row re-stamped during
the run then jumps past both the cursor and the cutoff and waits for the next run, which is the
intended result, not a skipped row. A business time, or any column a client can set, can move
backward behind the cursor and is never a position.

## Capped batch loop with `hasMore`

The run stops at a batch cap or a deadline and says whether work remains. A short batch is the
only proof that nothing is left. Rows a `SKIP LOCKED` claim passed over are held by another
claimer, who owns them; if that claim rolls back, they are due again on the next scheduled run,
so a short batch still ends this run's backlog. A cap that stops the run reports
`hasMore: true`, even when the last batch happened to drain the work; the continuation finds
nothing and stops:

```ts
interface RunResult {
  processed: number
  hasMore: boolean
}

export async function runOrderReconcile(config: ReconcileConfig): Promise<RunResult> {
  const deadline = Date.now() + config.runDeadlineMs
  let processed = 0
  for (let batch = 0; batch < config.maxBatchesPerRun; batch += 1) {
    if (Date.now() >= deadline) return { processed, hasMore: true }
    const items = await claimDueItems(config.batchSize, config.leaseInterval)
    await reconcileOrders(items)
    processed += items.length
    if (items.length < config.batchSize) return { processed, hasMore: false }
  }
  return { processed, hasMore: true }
}

export async function orderReconcileJob(config: ReconcileConfig): Promise<void> {
  const { hasMore } = await runOrderReconcile(config)
  if (hasMore) await enqueueContinuation('order-reconcile')
}
```

The persisted position is the work-item table itself: claimed and completed rows leave the due
set. A cursor sweep persists its position after each batch. The job asks for a continuation
instead of looping on.

## Tunables

Rule 8 in code. A bad value fails at startup:

```ts
interface Bound {
  default: number
  max: number
}

export function readBound(name: string, raw: string | undefined, bound: Bound): number {
  const value = raw === undefined ? bound.default : Number(raw)
  if (!Number.isInteger(value) || value < 1 || value > bound.max) {
    throw new RangeError(`${name} must be an integer from 1 to ${bound.max}`)
  }
  return value
}

const batchSize = readBound('ORDER_RECONCILE_BATCH_SIZE', env.ORDER_RECONCILE_BATCH_SIZE, {
  default: 200,
  max: 1000,
})
```

## Bounded DELETE through a CTE

DELETE has no `LIMIT`, so select the ids in a CTE and delete by join. The partial index serves the
retention predicate, and `$1` is the cutoff and `$2` the batch size. The CTE takes no lock: the
DELETE repeats the retention predicate on the row it deletes, so a row that changed after the
CTE read it is left alone, and two overlapping runs delete each row once:

```sql
CREATE INDEX idx_invoice_delivery_work_items__completed_at
  ON invoice_delivery_work_items (completed_at, id)
  WHERE completed_at IS NOT NULL;

WITH expired AS (
  SELECT id
  FROM invoice_delivery_work_items
  WHERE completed_at IS NOT NULL AND completed_at < $1
  ORDER BY completed_at, id
  LIMIT $2
),
deleted AS (
  DELETE FROM invoice_delivery_work_items AS item
  USING expired
  WHERE item.id = expired.id
    AND item.completed_at IS NOT NULL AND item.completed_at < $1
  RETURNING item.id
)
SELECT (SELECT count(*) FROM expired) AS candidates, (SELECT count(*) FROM deleted) AS deleted;
```

When the ids were read by an earlier statement, the write still carries the predicate:
`DELETE ... WHERE id = ANY($1) AND <still eligible>`. `FOR UPDATE SKIP LOCKED` belongs to the
[capped claim](due-work.md#due-timestamp-partial-index-capped-claim), where two workers must not take the same work item.

Report `hasMore` when `candidates` equals the batch size, and let the next run continue. The
deleted count can be lower, because a row another run deleted or one that stopped being eligible
is skipped. A sweep that has only the deleted count, from one `DELETE ... RETURNING`, runs again
when it equals the batch size; a short page then ends a run early at worst, and the next
scheduled run continues.

## Deduplicate against a large table

Do not load every existing key to diff against a candidate list. Ask the table about the
candidates only, in chunks whose size is a bounded tunable. The candidates themselves come from a
capped page:

```sql
SELECT external_ref
FROM order_imports
WHERE account_id = $1 AND external_ref = ANY($2::text[]);
```

```ts
const known = new Set<string>()
for (const chunk of chunks(candidates, config.lookupChunkSize)) {
  const rows = await db.query(findKnownRefsSql, [accountId, chunk])
  for (const row of rows) known.add(row.external_ref)
}
const fresh = candidates.filter((ref) => !known.has(ref))
```

When the goal is only to insert the new rows, `INSERT ... ON CONFLICT DO NOTHING RETURNING` skips
the lookup.

## External listing with a continuation token

An object-storage or API listing loop caps the pages per run. When more remain, it enqueues a
continuation job carrying the provider's continuation token. Restarting from page one each run is
not a bound: items that keep failing at the front starve the rest.

```ts
export async function listingJob(
  { token, traversalId = randomUUID() }: { token?: string; traversalId?: string },
  config: ListingConfig,
): Promise<void> {
  let next = token // traversalId is minted when a traversal starts at page one
  for (let page = 0; page < config.maxPagesPerRun; page += 1) {
    const result = await provider.list({ continuationToken: next, maxKeys: config.pageSize })
    await enqueueItems(result.items)
    if (result.nextToken !== undefined && result.nextToken === next) {
      throw new Error('Provider repeated its continuation token') // never loop or re-enqueue it
    }
    next = result.nextToken
    if (!next) return
  }
  // The traversal id keeps a provider that reuses a token across traversals from colliding.
  await queue.add(
    'listing',
    { token: next, traversalId },
    { jobId: `listing__${traversalId}__${next}` },
  )
}
```

## Verify with a plan

Read the plan as [reading plans](../../postgres-node-performance-tuning/references/reading-plans.md)
says, at representative table sizes and inside a transaction you roll back when the statement
writes. For a sweep, the `due` query of the
[capped claim](due-work.md#due-timestamp-partial-index-capped-claim) should plan as a `Limit` over a
`LockRows` over an index scan on the partial index, with no `Sort` between the scan and the
`Limit`: an index scan that feeds a `Sort` below the `Limit` still reads every match.

Under contention, `SKIP LOCKED` passes over rows other claimers hold, and those rows sit under the
`Limit`, so the scan reads the cap plus the rows concurrent claims hold. That stays bounded by the
number of workers times the batch size when claims are short, so keep the claim transaction to the
claim statement, and check the index scan's actual rows while several workers claim at once.
