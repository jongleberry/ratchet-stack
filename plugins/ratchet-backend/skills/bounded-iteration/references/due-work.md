# Work that is due

Read this when rows carry a due time, a failure state, a dirty mark, or an interval.

Synthetic examples for [bounded iteration](../SKILL.md). `db.query` stands for the consumer's
executor and `config` for its runtime configuration; every cap in SQL is a bound parameter.
`min_uuidv7(timestamptz)` stands for the consumer's helper that returns the smallest UUIDv7 for a
timestamp, like the lower-bound helper in
[performance patterns](../../postgres-node-performance-tuning/references/performance-patterns.md).
Comments on tables and columns are omitted for space.

## Due timestamp, partial index, capped claim

A work-item row exists only while work is pending, so the index covers only rows a claim can pick:

```sql
CREATE INDEX idx_invoice_delivery_work_items__available_at
  ON invoice_delivery_work_items (available_at, id)
  WHERE completed_at IS NULL;
```

One claim takes at most `$1` due rows. Competing workers skip rows another worker holds, and the
lease moves `available_at` to its expiry, so an abandoned claim is due again through the same index
without an `OR` in the predicate:

```sql
WITH due AS (
  SELECT id
  FROM invoice_delivery_work_items
  WHERE completed_at IS NULL AND available_at <= now()
  ORDER BY available_at, id
  LIMIT $1
  FOR UPDATE SKIP LOCKED
)
UPDATE invoice_delivery_work_items AS item
SET lease_token = gen_random_uuid(),
    leased_at = now(),
    lease_expires_at = now() + $2::interval,
    available_at = now() + $2::interval,
    attempt_count = item.attempt_count + 1
FROM due
WHERE item.id = due.id
RETURNING item.id, item.invoice_id, item.lease_token;
```

Renewal moves `lease_expires_at` and `available_at` to the same new deadline, so a renewed lease
is not due. Renewal, completion, and failure all add `AND lease_token = $mine`; see
[table shapes](../../postgres-schema-design/references/table-shapes.md).

## A failed row leaves the front

A sweep ordered oldest first, with a failure left as it was, selects the same failing rows at the
head of every run. A few hundred rows a provider rejects for good then fill every batch, and
nothing newer is processed. Push a failed row back, and retire it after a set number of attempts.

```sql
ALTER TABLE shipments_outbox
  ADD COLUMN attempts int NOT NULL DEFAULT 0,
  ADD COLUMN rejections int NOT NULL DEFAULT 0,
  ADD COLUMN due_at timestamptz NOT NULL DEFAULT now(),
  ADD COLUMN failed_at timestamptz,
  ADD COLUMN last_error text;

CREATE INDEX shipments_outbox_due ON shipments_outbox (due_at)
  WHERE sent_at IS NULL AND failed_at IS NULL;

-- Select: only due rows, through the partial index.
SELECT id FROM shipments_outbox
 WHERE sent_at IS NULL AND failed_at IS NULL AND due_at <= now()
 ORDER BY due_at
 LIMIT $1;

-- On failure: back off. $4 is true only for a rejection a retry cannot fix (a 400 or 422 for bad
-- data), not a timeout, 5xx, or 429. Retire after $3 such rejections.
UPDATE shipments_outbox
   SET attempts = attempts + 1,
       rejections = rejections + CASE WHEN $4 THEN 1 ELSE 0 END,
       last_error = $2,
       due_at = now() + least(interval '6 hours', interval '1 minute' * power(2, least(attempts, 9))),
       failed_at = CASE WHEN $4 AND rejections + 1 >= $3 THEN now() END
 WHERE id = $1 AND sent_at IS NULL;
```

- The exponent is capped before the multiplication, so a high attempt count cannot overflow
  `interval` and leave the row unretired.
- The backoff moves a failed row behind the rows that are due now, so one failure cannot hold the
  head of the line.
- Only a permanent rejection counts toward retirement. An outage longer than the backoff
  schedule then delays rows instead of retiring every row in flight.
- The terminal `failed_at` keeps the set of rows that will never succeed from growing. Retried
  forever, even hourly, they accumulate until they fill every run, and the line is blocked again.
- Count the retired rows and alert on that count. A person fixes the cause, then clears
  `failed_at`, sets `attempts` and `rejections` to 0, and sets `due_at = now()` to send the row again with a fresh
  set of attempts.
- A cursor that moves past failed rows also clears the head, but it needs another pass to retry
  them; prefer the due time.
- A failure is not the only outcome that leaves a row at the front. A row skipped because its host
  is backing off, a claim another worker won, a rate limit, or a throw before the due time is
  written each leave the sort column where it was. Each such outcome either advances the column
  or is filtered out by the selection before it takes a slot of the run's capacity. Test it with
  more stuck rows than one run's capacity, all older than some healthy due rows, and assert that
  the healthy rows are dispatched.

### Outcome times when the intervals are configured

A stored `due_at`, as above, fits a backoff fixed when the failure is written. When the refresh and
retry intervals come from configuration that can change, a stored next-attempt time would need a
backfill on every change. Store the outcome times instead, `last_succeeded_at` and
`last_failed_at`, and compute due-ness in the query from the configured intervals.

Walk one lane per state, each with its own partial index, so due-ness is a range on the lane's
sort key and each walk stops at its first row that is not due:

```sql
CREATE INDEX idx_items__healthy ON items (last_succeeded_at NULLS FIRST, id)
  WHERE last_failed_at IS NULL OR last_failed_at < last_succeeded_at;
CREATE INDEX idx_items__failing ON items (last_failed_at, id)
  WHERE last_failed_at IS NOT NULL
    AND (last_succeeded_at IS NULL OR last_failed_at >= last_succeeded_at);

-- Healthy lane. $1 = now() - the configured refresh interval.
SELECT id FROM items
 WHERE (last_failed_at IS NULL OR last_failed_at < last_succeeded_at)
   AND (last_succeeded_at IS NULL OR last_succeeded_at <= $1)
 ORDER BY last_succeeded_at NULLS FIRST, id
 LIMIT $2;

-- Failing lane. $1 = now() - the configured retry interval.
SELECT id FROM items
 WHERE last_failed_at IS NOT NULL
   AND (last_succeeded_at IS NULL OR last_failed_at >= last_succeeded_at)
   AND last_failed_at <= $1
 ORDER BY last_failed_at, id
 LIMIT $2;
```

- A repeat failure advances the failing lane's sort key, so the row leaves the front without a
  separate due time. Retirement after a set number of permanent rejections still applies.
- One walk ordered by `last_succeeded_at` keeps failing rows at its front, and reads them on
  every run even when it filters them out.
- A rate limit or backoff that belongs to a host is an until-time on the host row, and the lanes
  filter it in SQL. Do not record it on each item, and do not defer the item's job when the
  dispatcher re-selects due rows and counts them against its capacity. When one host can hold
  many due rows, cap the rows each walk reads as well as the rows it dispatches.
- Test both properties: more failing rows than one run's capacity, older than the healthy due
  rows, and the healthy rows are still dispatched; and a change to a configured interval changes
  which rows are due with no write.

## Dirty marker or work item

Do not walk every order to find the few that need reconciling. The writer that changes an order
marks it in the same transaction, and the reconciler claims only marks, as above:

```sql
CREATE TABLE order_reconcile_work_items (
  id uuid NOT NULL DEFAULT uuidv7(),
  order_id uuid NOT NULL,
  available_at timestamptz NOT NULL DEFAULT now(),
  lease_token uuid,
  leased_at timestamptz,
  lease_expires_at timestamptz,
  attempt_count integer NOT NULL DEFAULT 0,
  generation integer NOT NULL DEFAULT 0,
  completed_at timestamptz,
  CONSTRAINT pk_order_reconcile_work_items PRIMARY KEY (id),
  CONSTRAINT uq_order_reconcile_work_items__order_id UNIQUE (order_id),
  CONSTRAINT fk_order_reconcile_work_items__order_id FOREIGN KEY (order_id)
    REFERENCES orders (id) ON DELETE CASCADE
);

INSERT INTO order_reconcile_work_items (order_id)
VALUES ($1)
ON CONFLICT (order_id) DO UPDATE
SET available_at = GREATEST(order_reconcile_work_items.available_at, now()),
    completed_at = NULL,
    generation = order_reconcile_work_items.generation + 1;
```

The claim above applies with `order_id` for `invoice_id`, and its `RETURNING` also includes
`generation`, so `$claimed` is captured in the same statement as the lease. Completion adds
`AND generation = $claimed`. A re-mark never makes a leased row due early, since
the claim moved `available_at` to the lease expiry. A completion that finds a newer generation
releases the lease with `available_at = now()`, and the next claim takes the row again. Run cost
follows the number of changes, not the number of orders. A job fanned out per account reads by
parent id, `WHERE account_id = $1`, for the one account it was started for.

## Per-row interval: one bucket per threshold

When the rule lives on the row, such as a per-site refresh interval, compare the stored fact with
a bound per distinct threshold value, never with another column. `swept_at` stores when the last
_completed_ sweep started; set it from the sweep's own start time when the sweep reports no more
work. Each interval value is a bucket the index can seek into. A recursive CTE walks the leading
column of the index one distinct value at a time (a loose index scan, or skip scan), so finding
the buckets reads one index entry per bucket, not every enabled site. Each bucket is capped on its
own, so one busy bucket cannot starve the others. Each branch inside a bucket has its own cap too,
so a steady stream of never-swept sites cannot starve overdue rows. A run returns at most
2 times `$1` rows per bucket:

```sql
CREATE INDEX idx_sites__refresh_due
  ON sites (refresh_interval_days, swept_at NULLS FIRST, id)
  WHERE is_enabled;

WITH RECURSIVE bucket AS (
  (SELECT refresh_interval_days FROM sites
   WHERE is_enabled
   ORDER BY refresh_interval_days LIMIT 1)
  UNION ALL
  SELECT next_bucket.refresh_interval_days
  FROM bucket
  CROSS JOIN LATERAL (
    SELECT refresh_interval_days FROM sites
    WHERE is_enabled AND refresh_interval_days > bucket.refresh_interval_days
    ORDER BY refresh_interval_days LIMIT 1
  ) next_bucket
)
SELECT due.id, bucket.refresh_interval_days
FROM bucket
CROSS JOIN LATERAL (
  (SELECT id FROM sites
   WHERE is_enabled AND refresh_interval_days = bucket.refresh_interval_days
     AND swept_at IS NULL
   ORDER BY id LIMIT $1)
  UNION ALL
  (SELECT id FROM sites
   WHERE is_enabled AND refresh_interval_days = bucket.refresh_interval_days
     AND swept_at < now() - bucket.refresh_interval_days * interval '1 day'
   ORDER BY swept_at, id LIMIT $1)
) due;
```

This is a complex shape: keep it only with `EXPLAIN ANALYZE` plans showing it beats the plain
query.

The loose scan beats a small thresholds table here because the intervals are chosen per row and
there is no second source of truth to drift. If the intervals are a fixed, reviewed set, a
thresholds table is just as bounded. Either way the bucket count must itself be bounded, for
example by a `CHECK` that restricts `refresh_interval_days` to the allowed values. Declare the
column `NOT NULL` with a default as well: a NULL interval is never enumerated by the loose scan
(`>` skips NULL) and never compares as due, so that site would never be swept.

Comparing `swept_at < now() - refresh_interval_days * interval '1 day'` alone cannot use an index:
the right side depends on the row's own column, and `timestamptz + interval` is not immutable, so
the sum cannot be indexed or stored as a generated column. Inside a bucket the interval is a
constant, so the bound is a plain range on `swept_at`.

Each condition is its own branch. `swept_at IS NULL OR swept_at < $bound` is not one index range:
the planner makes `refresh_interval_days = k` the index condition and applies the `OR` as a filter.
When fewer rows are due than the cap, that scan reads every row in the bucket. Verify by rows, not
scan type: the plan's actual rows read stay close to the rows returned, and `Rows Removed by
Filter` is near zero.

## Age milestones from the UUIDv7 key

An account crosses age `M` when `now - M` passes its creation time, which the key encodes. So
"crossed `M` since the last run" is a primary-key range with no stored column. `$1` is the previous
run's time minus an overlap (the window start), `$2` the window end, fixed when the window opens,
`$3` the milestone interval, `$4` the last `id` already read (the nil UUID at the start of a
window), and `$5` the cap. This holds only when ids are minted at creation and never for imports
or backfills; where that is not guaranteed, drive milestones from an indexed immutable `created_at`
range instead (see the [parent lower bound](../../postgres-partitioning-uuid-v7/references/partition-lifecycle.md#parent-lower-bound)
conditions on historical ids):

```sql
CREATE INDEX idx_accounts__open ON accounts (id) WHERE closed_at IS NULL;

SELECT id FROM accounts
WHERE id >= min_uuidv7($1::timestamptz - $3::interval)
  AND id <  min_uuidv7($2::timestamptz - $3::interval)
  AND id >  $4
  AND closed_at IS NULL
ORDER BY id
LIMIT $5;
```

Without the partial index, `closed_at IS NULL` is a filter on the primary-key range, and a window
where most accounts are closed reads every one of them. Verify by rows: the plan's rows read stay
close to the rows returned.

A window can hold more accounts than the cap, so persist the last `id` returned after each batch
and page inside the fixed window with `id > $4`. Advance the window only after a short batch: the
next window starts an overlap before this one's end (`$2`), with the nil UUID as `$4`. Moving the
start to the window's end after a capped batch would skip the accounts not yet read. This is the
`age_milestone` signal's `last_id` in the cursor table of
[one dispatcher per signal](dispatch-and-repair.md#one-dispatcher-per-signal).
