# Writes and retries

Read this when writing or reviewing a DynamoDB conditional write, a transaction, a batch, or a
consumer that writes from events. Examples use the AWS SDK for JavaScript v3 with
`@aws-sdk/lib-dynamodb`.

## Conditions instead of read-then-write

```ts
// Create once: fails with ConditionalCheckFailedException if the item exists.
new PutCommand({ TableName, Item: order, ConditionExpression: 'attribute_not_exists(pk)' })

// Optimistic update: fails if someone else wrote since we read version 7. The request id
// records which write made version 8, so a retry can tell its own write from another's.
new UpdateCommand({
  TableName,
  Key,
  UpdateExpression: 'SET #s = :s, #v = :next, last_request = :requestId',
  ConditionExpression: '#v = :expected',
  ExpressionAttributeNames: { '#s': 'status', '#v': 'version' },
  ExpressionAttributeValues: {
    ':s': 'shipped',
    ':expected': 7,
    ':next': 8,
    ':requestId': requestId,
  },
})
```

On a failed version check, read again and decide again; do not overwrite. If the check failed on
a retry, the stored `last_request` says whether the write that won was this one (see below).

## Ambiguous outcomes

A timeout, a dropped connection, or a 5xx after the request was sent leaves the write's outcome
unknown. The SDK retries some of these by itself. Every write that can be retried, by the SDK or
by the caller, must give the same result when applied twice.

| Write                                      | Safe to repeat?                                                     |
| ------------------------------------------ | ------------------------------------------------------------------- |
| Unconditional `PutItem` or `SET`           | Only if no one else writes the item: a repeat erases a newer change |
| `PutItem` or `UpdateItem` with `#v = :exp` | Yes: a repeat after any other write fails its condition             |
| `UpdateItem ADD balance :amount`           | No: applied twice, it adds twice                                    |
| `attribute_not_exists` create              | Yes, the retry fails its condition (see below)                      |
| `TransactWriteItems` with a token          | Yes, within the token's window                                      |

The window between a timed-out attempt and its retry is long enough for another writer to change
the item, so an item more than one writer updates takes a version condition on every write.

Make a non-idempotent update safe by recording the request id with it, in one transaction:

```ts
new TransactWriteCommand({
  ClientRequestToken: requestId, // idempotent for 10 minutes after the first call (as of 2026-12)
  TransactItems: [
    {
      Put: {
        TableName,
        Item: { pk: `ACCOUNT#${accountId}`, sk: `CREDIT#${requestId}`, amount },
        ConditionExpression: 'attribute_not_exists(sk)',
      },
    },
    {
      Update: {
        TableName,
        Key: { pk: `ACCOUNT#${accountId}`, sk: 'BALANCE' },
        UpdateExpression: 'ADD balance :amount',
        ExpressionAttributeValues: { ':amount': amount },
      },
    },
  ],
})
```

The `CREDIT#<request-id>` item keeps the update from applying twice after the token's window, for
as long as the item is kept. Reusing a token with different parameters fails with
`IdempotentParameterMismatch`.

## A failed condition on a retry

When a retry fails its condition, the first attempt may have applied. Before reporting a
conflict, check whether the stored item is the one you wrote: read it, or set
`ReturnValuesOnConditionCheckFailure: "ALL_OLD"` on the write to get it with the error at no extra
read cost. Only an identity unique to this write proves it applied: store a request id on the
item in the same write (`SET last_request = :requestId`), and return success when the stored item
carries it. A version match alone is no evidence, since two writers that both read version 7 both
write version 8, and a match can mean the other writer won and this update never applied.

A `last_request` field proves the write only until the next write replaces it. When a write must
never apply twice, keep a per-request item (`CREDIT#<request-id>`, as in the transaction above)
instead: it stays until you delete it, whatever writes the item gets meanwhile.

## Transactions

- At most 100 actions on 100 distinct items, 4 MB in total (as of 2026-12). Two actions on the
  same item in one transaction fail validation.
- A cancelled transaction raises `TransactionCanceledException` with `CancellationReasons`, one
  entry per action in the order sent. Read the codes:
  - `ConditionalCheckFailed`: the data said no. Return that answer; a retry gets the same one.
    The exception is the condition on a request-id item (`attribute_not_exists` on
    `CREDIT#<request-id>`): failing it means this request already applied, so return success
    with the earlier result, not a rejection.
  - `TransactionConflict`: another transaction held an item. Retry with backoff.
  - A throttling or capacity code: retry with backoff.
  - `ValidationError`: a bug in the request. Do not retry.
- An item-level write that conflicts with a transaction in progress raises
  `TransactionConflictException`; retry it with backoff.

## Batches

`BatchWriteItem` takes at most 25 puts and deletes, `BatchGetItem` at most 100 keys (as of
2026-12). Neither is atomic: each item succeeds or fails alone, and the response lists what was
not done.

```ts
class UnprocessedWritesError extends Error {
  constructor(readonly pending: WriteRequest[]) {
    super(`${pending.length} writes left unprocessed`)
  }
}

async function writeAll(requests: WriteRequest[], maxAttempts = 6) {
  let pending = requests
  for (let attempt = 0; pending.length > 0; attempt++) {
    if (attempt === maxAttempts) {
      throw new UnprocessedWritesError(pending) // the caller resubmits exactly these
    }
    if (attempt > 0) await sleep(Math.random() * Math.min(5_000, 100 * 2 ** attempt)) // full jitter
    const res = await client.send(new BatchWriteCommand({ RequestItems: { [TABLE]: pending } }))
    pending = res.UnprocessedItems?.[TABLE] ?? []
  }
}
```

- Resend only `UnprocessedItems` or `UnprocessedKeys`; they have the same shape as the request.
  Resending the whole batch repeats writes that succeeded.
- Back off exponentially with jitter. AWS recommends exponential backoff; retrying at once hits
  the same throttled partition.
- Cap the attempts, and fail with what is left, carrying the items on the error so the caller
  can resubmit exactly those. Dropping the unprocessed items loses writes
  silently; looping forever hangs the job.
- Split input longer than the limit into chunks before sending.

## Out-of-order and repeated events

A stream, a queue, or a webhook can deliver an update late, twice, or after a newer one. Write
each with a condition that it is newer than what is stored:

```ts
ConditionExpression: "attribute_not_exists(pk) OR #v < :incoming",
```

A failed condition here means the event is stale: acknowledge it and drop it. This also stops a
replay from recreating an item after a delete, when the delete leaves a tombstone with its version
(see [key design](key-design.md)).

## Testing

DynamoDB Local differs from the service (as of 2026-12): it ignores provisioned throughput and
never throttles, does not raise `TransactionConflictException`, and runs a parallel scan in
sequence. Test those paths by injecting the errors:

- Add SDK middleware, or stub the client, to return `UnprocessedItems` on the first call, a
  `ProvisionedThroughputExceededException`, a `TransactionCanceledException` with chosen reasons,
  or a timeout after the write applied.
- Assert that retries stop at the cap, that only unprocessed items are resent, and that no update
  is lost or applied twice.
