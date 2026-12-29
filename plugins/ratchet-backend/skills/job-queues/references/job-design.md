# Job design

Detail for the rules in [SKILL.md](../SKILL.md#payloads-and-replay).

## Payloads

The producer passes ids, and the processor reads the rows when the job starts:

```ts
// Rejected: the email was read at enqueue. A user who changed it before the job ran, or before
// a retry, gets the receipt at the old address.
await billing.add('send-receipt', { userId, email: user.email, plan: user.plan, amount })

// Accepted: the job re-reads current state and exits when there is nothing to do.
await billing.add('send-receipt', { invoiceId }, { jobId: `receipt-${invoiceId}` /* ... */ })

async function sendReceipt(job: Job<{ invoiceId: string }>) {
  const invoice = await invoices.findWithCustomer(job.data.invoiceId)
  if (!invoice || invoice.receiptSentAt) return // deleted, or already done
  await mailer.sendReceipt(invoice)
  await invoices.markReceiptSent(invoice.id)
}
```

- Copying fields "to save a query" saves one read by primary key and acts on whatever was true
  at enqueue. A retry hours later acts on it again.
- A job enqueued for one change carries that change's version or sequence number. The processor
  exits when the row has moved past it, and makes its write conditional on the version
  (`UPDATE … WHERE id = $1 AND version = $2`), treating zero updated rows as stale, so an older
  job never overwrites newer state even when the row changes between the read and the write.
  This is for work that newer state replaces, such as syncing a row or recomputing a value.
- Work that every event needs, such as a notice for each email change, gets its own row or event
  record and a job id keyed to it, as the receipt job does. A version check against the shared
  row would drop the first of two quick changes.

## Sends

An email, a webhook, or a third-party API call cannot commit together with your database write, so
no processor that makes one is exactly-once. A crash lands between the send and the write that
records it, and the two orders fail differently. Declare which one each processor is in, in a
comment above it:

- **Retryable.** Send, then write the sent marker. A crash after the send and before the job
  completes sends again, so the recipient may get it twice. This is the `sendReceipt` order above.
- **At-most-once.** Commit the sent marker, then send. Any failure after the marker loses the
  send: a crash, and also a provider timeout, a 5xx, or a rate limit, which are far more common.
  The retry sees the marker and exits. Nothing is delivered twice, and nothing re-drives the one
  that was lost. Choose this mode only when the recipient can ask again.

Pick by which error costs the recipient less. A receipt, a digest, or a "your export is ready"
notice is retryable: a repeat is noise and a missing one is a support ticket. A message that is
harmful when repeated or that carries a one-use value, such as a password reset or a login code,
is at-most-once: the person can ask again. The rare repeat that SKILL.md accepts for a paid call is the retryable mode. Where the provider accepts an idempotency key derived
from the job id, pass it in either mode; it narrows the repeat and does not remove it. Do not
describe either mode as exactly-once, and do not add a local receipt ledger to chase it; see
[SKILL.md](../SKILL.md#payloads-and-replay). A payload that carries a value the recipient redeems
is removed on completion, per the payload rule there.

```ts
// At-most-once: a password reset. Any failure after the marker loses this send; the user requests another.
async function sendReset(job: Job<{ resetId: string }>) {
  const claimed = await resets.markSent(job.data.resetId) // UPDATE ... WHERE sent_at IS NULL
  if (!claimed) return // already sent, or gone
  await mailer.sendReset(await resets.findWithUser(job.data.resetId))
}
```

## What the row records

Legal, privacy, and irreversible work (a
takedown, an account deletion, a payment, a moderation action) keeps a row per attempt with
status, error, time, and actor, which must survive a flush of the queue store. Work that can be
recomputed (a feed, a count, a cache) keeps none; the next sweep picks up what was lost.

## Job ids and deduplication

- A custom `jobId` is a hard uniqueness key. Keep colons, curly braces, and control characters
  out of it.
- Under numeric `removeOnComplete` or `removeOnFail`, the claim lasts until the terminal record is
  trimmed. Before pairing a stable id with numeric retention, pick one:
  - drop the custom id when `simple` or `throttle` deduplication already collapses duplicates;
  - release the claim at completion with `removeOnComplete: true` and `removeOnFail: true`, which
    also frees the id after a terminal stall;
  - time-bucket the id for periodic self-healing work, with `throttle` deduplication;
  - add a reactivation helper that removes only the finished record behind a skipped id, for work
    that must replay on demand;
  - key the id by entity and triggering event, so an overlapping sweep collapses and a new event
    enqueues.
- Pick deduplication by meaning: throttle for dispatchers, debounce only for delay-reset work
  without lanes, simple for one-shot suppression. The modes' names and windows differ by
  library ([library names](library-names.md)). On glide-mq, `debounce` has no time window: it
  replaces the tracked job while that job is delayed or prioritized and skips while it is
  waiting or active, and a `ttl` beside it is ignored (checked on glide-mq 0.20).
- When merging queues, namespace job names, job ids, deduplication ids, scheduler ids, and lane keys
  by domain, and size the worker for the combined load.

## Moving a family between queues

During a rolling deploy, producers and workers of the old and the new version run at once. A
change that both registers a family's processor on the destination queue and points the producer
there lets a new producer enqueue a job that an old destination worker picks up, with no
processor for its name. Jobs still waiting or delayed on the source queue when its worker goes
are never processed. Move a family in three deploys:

1. **Add the processor to the destination worker**, with no producer change.
2. **Switch the producer** to the destination queue once every running worker has that processor.
3. **Remove the source worker after the source queue has drained**, with step 2 fully deployed so
   no old producer still adds to it: no waiting, delayed, or
   active job of the family, and its scheduler entries deleted, since a live scheduler keeps
   adding to the old queue. Then remove the queue.

One change is acceptable only when both hold: a sweep re-enqueues the family's work from rows
within a time its readers can wait out, and nobody waits on a single job. Say so in the pull
request. Without the sweep a lost job is lost for good; in review, ask for the three steps.

**A job name with no processor is retried, not failed for good and not completed.** A worker
that gets one throws an ordinary error and logs the name, so the job backs off and a later
attempt reaches a worker that has the processor. The unrecoverable error drops a job a newer
worker could run, and returning normally completes it with the work undone. Give the family
enough attempts and backoff to outlast a deploy. This narrows the window; it does not replace
the order above, because attempts run out.

## Schedulers

- Keep `delay`, `deduplication`, `parent`, and `jobId` out of a scheduler template: a scheduler
  tick never applies them, and glide-mq rejects them (BullMQ rejects `jobId`). Put
  deduplication on the producer's own manual enqueue.
- Schedule the real processor job; a trampoline job that enqueues the real one adds a hop and
  nothing else. Know whether runs can overlap: BullMQ produces the next job when the previous one
  starts ([library names](library-names.md)).
- Keep every scheduler definition in one registry, with its id, repeat rule, and job template.
  Removing an entry must delete the live scheduler, or it keeps firing from the queue store.

## Flows

- Put explicit retry options on every parent and every child. A node with none inherits defaults
  nobody chose.
- A flow's parent resumes from persisted state after its children, never by waiting on them in a
  processor.
- Await, return, or aggregate every fan-out enqueue. Persist intent before fan-out, use stable
  dedup ids, and advance a cursor or mark completion only after the children are enqueued.

## Backfills

- Replay only idempotent "ensure" effects, per
  [bounded iteration](../../bounded-iteration/SKILL.md) rule 16.
- Stream an exhaustive durable source by cursor and enqueue bounded batches from one throttled
  dispatcher, per [bounded iteration](../../bounded-iteration/SKILL.md).
- Exclude an irreversible external send, such as an email or a charge, unless a sent marker
  committed before the send makes the replay safe (the at-most-once mode in
  [sends](#sends); a marker written after the send does not). Record each exclusion and its reason where the registry lives.
- Test at the service boundary against real PostgreSQL, the queue store, and the queue library. Find an enqueued job
  by id or `searchJobs`, not by listing the waiting state, which other tests share.

## Derived statistics

Refresh a derived statistic (a count, a rank, a rollup) in a job that is asynchronous and
debounced, never awaited on the write path. The write commits without it, and a burst of writes
collapses into one refresh.

## Paid calls

**A paid or external call follows the work's own state.** Decide whether to make it from the
entity's state re-read at the start, a stable job id, and the provider's idempotency key, and
accept a rare repeat after a crash between the call and the write. That allowance is for a call
that costs you, such as a model or a paid API. A call that moves a customer's money passes the
provider's idempotency key, derived from the job id, and is not retried without one. Do not
build a local reservation, receipt ledger, or "may have been billed" state to deduplicate a
call: that state needs its own recovery, and while it is ambiguous it blocks the work. Billing,
usage, telemetry, and analytics records are reporting. Write them per request, and never read
them at runtime to decide, gate, or deduplicate work.
