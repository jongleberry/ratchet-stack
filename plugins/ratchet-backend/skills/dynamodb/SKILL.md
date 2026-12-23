---
name: dynamodb
description: You must load this before you answer or act when writing or reviewing DynamoDB code or table design - a key schema, a GSI, a Query, Scan, or paginator, a conditional or transactional write, a BatchWriteItem or BatchGetItem retry, TTL, or a review of a diff that does. Covers designing keys from access patterns, bounding reads, idempotent writes, and retrying only what failed.
---

# DynamoDB

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules are for code that reads or writes production tables, including a one-off backfill. A
test against DynamoDB Local or a mocked client may scan, read every page, and skip backoff.

The general rules for loops and lists hold here too:
[bounded-iteration](../bounded-iteration/SKILL.md) for sweeps, exports, and backfills, and
[list-reads](../list-reads/SKILL.md) for a page an API returns. This skill adds what DynamoDB
changes about them.

## Design keys from access patterns

1. **List the access patterns before the keys.** For each read: who asks, by which key, in which
   order, with what page size, and how fresh it must be. The partition key is the thing every
   read names; the sort key is the range those reads walk. A table designed from entities instead
   of reads ends in scans and filters.
2. **The partition key carries the tenant.** Every item a tenant owns sits under a key that names
   the tenant, so no read can cross tenants by a missing filter, and one tenant's load spreads
   over its own partitions.
3. **The sort key orders what is read as a range.** Put the time or sequence a history is read by
   in the sort key (`ORDER#2026-12-18T10:00:00Z#<id>`), so a window is a key condition and not a
   filter.
4. **Each GSI has a named consumer.** Write which access pattern reads it. Make it sparse (only
   items carrying the index key appear) and project only the attributes that read uses. Every
   write to a projected attribute is also a write to the index, so an unused index costs on every
   write.
5. **Spread a hot key.** A key that takes most of the traffic (one global counter, today's bucket,
   a celebrity tenant) throttles its partition while the table is idle. Shard the key with a
   suffix read back in parallel, or bucket by time.
6. **Current state does not expire with history.** TTL deletes history items; the item that holds
   the current state has no TTL, or a later read finds nothing. A delete leaves a tombstone or a
   version, so a late or replayed event cannot recreate what was deleted.

The details, with examples, are in [key design](references/key-design.md). Read it when choosing
or reviewing a key schema, an index, or TTL.

## Read only what the answer needs

7. **Query, not Scan.** A Scan reads the whole table. Application code uses Query on a key. A
   Scan is for an administrative job that is meant to read everything; it is bounded like any
   sweep, rate-limited, and says why in a comment.
8. **Put the range in the key condition, not in a filter.** A `FilterExpression`, or a
   `.filter()` after the read, runs after DynamoDB has read the items: it consumes the same read
   capacity and counts against the 1 MB page as if every item were returned (as of 2026-12). A
   date window over a history belongs in `KeyConditionExpression` on the sort key
   (`BETWEEN :from AND :to`). A filter is fine for discarding a few items in a range the key
   already bounds.
9. **Read one page per request.** Never collect every page of a Query or Scan into memory in a
   request path (`for await` over a paginator with no cap, or a `do ... while (LastEvaluatedKey)`
   loop). Set `Limit`, return the items with `LastEvaluatedKey` as an opaque cursor, and let the
   caller ask for the next page. A job that must read many pages caps pages per run, as in
   [bounded-iteration](../bounded-iteration/SKILL.md).
10. **`Limit` counts items read, not items returned.** With a filter, a page can come back short
    or empty with a `LastEvaluatedKey`. Only a missing `LastEvaluatedKey` ends the list.
11. **A GSI is eventually consistent.** `ConsistentRead: true` on a GSI query is rejected with a
    `ValidationException` (as of 2026-12). A read that must see a write just made reads the base
    table by key with `ConsistentRead: true`.
12. **Measure reads per access pattern.** Request `ReturnConsumedCapacity: "INDEXES"` and compare
    `ScannedCount` (items read) with `Count` (items returned) across every page, in a test at
    representative size. A read that returns 12 items after reading 10,000 needs a key, not a
    bigger budget.

[Reads and capacity](references/reads-and-capacity.md) has the page loop, the cursor, and the
measurement. Read it when writing or reviewing a Query, a Scan, or a paginator.

## Make every write safe to repeat

13. **Write with a condition, not read-then-write.** Create with
    `attribute_not_exists(pk)`; update with a version check (`#v = :expected`). Two writers that
    each read and then write lose one update; a condition makes the second fail instead.
14. **A timed-out write is ambiguous.** The request may have applied. Retry it only when applying
    it twice gives the same result, even if another writer changed the item in between: a
    conditional create keyed by a request id, a write conditioned on the version it read, or a
    `TransactWriteItems` with the same `ClientRequestToken` (idempotent for 10 minutes, as of
    2026-12). An unconditional put or `SET` is not, on an item others write: the repeat erases
    their change. An `ADD` or a counter update is not either; record the request id in the same
    transaction and condition on its absence.
15. **A failed condition on a retry may be your own first attempt.** Write a request id with the
    change, then read the item (or ask for it with `ReturnValuesOnConditionCheckFailure:
    "ALL_OLD"`) and treat the item carrying your request id as success. A matching version alone
    is no evidence: another writer that read the same version wrote it too.
16. **Read why a transaction was cancelled.** `TransactionCanceledException` carries one
    `CancellationReasons` entry per action, in order. `ConditionalCheckFailed` is a business
    answer, not something to retry; a conflict or throttle is retried with backoff.
17. **Retry only what the batch did not do.** `BatchWriteItem` and `BatchGetItem` return
    `UnprocessedItems` or `UnprocessedKeys`. Resend only those, with exponential backoff and
    jitter, a cap on attempts, and an error naming what is left when the cap is reached. Never
    resend the whole batch and never drop the rest. A batch is not atomic: each item succeeds or
    fails alone.
18. **Order events by version, not arrival.** A stream or queue can deliver an update late or
    twice. Write it with a condition that its version or timestamp is newer than the stored one.

[Writes and retries](references/writes-and-retries.md) has examples for each. Read it when
writing or reviewing a conditional write, a transaction, a batch, or an event consumer.

## Test what the emulator does not show

19. **DynamoDB Local is not the service.** It ignores provisioned throughput, so it never
    throttles; it does not raise transaction conflicts; and it runs a parallel scan in sequence
    (as of 2026-12). Test throttling, conflicts, and partial batches by injecting the errors in
    the client (an SDK middleware or a stub), and assert that retries stop and no update is lost
    or applied twice.

## Checks

Where the no-mistakes skill is installed, its `dynamodb-access-safety` rule finds application
scans, unbounded paginators, dropped `LastEvaluatedKey`, strong reads on a GSI, discarded
unprocessed batch items, and unbounded retry loops in TypeScript and Rust. Its `dynamodb budgets`
command checks recorded metrics against a per-pattern budget. Check which rules and options the
installed version has before relying on one.
