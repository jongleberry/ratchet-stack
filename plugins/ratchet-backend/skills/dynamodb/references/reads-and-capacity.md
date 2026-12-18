# Reads and capacity

Read this when writing or reviewing a DynamoDB Query, Scan, or paginator. Examples use the AWS
SDK for JavaScript v3 with `@aws-sdk/lib-dynamodb`; the same rules hold in every SDK.

## One page per request

An endpoint returns one page and a cursor. It does not walk every page.

```ts
// Wrong: reads every order the tenant has ever placed, on every request.
const items = [];
for await (const page of paginateQuery({ client }, input)) items.push(...page.Items);
return items;
```

```ts
// Right: one bounded page; the caller passes `cursor` back for the next one.
export async function listOrders(tenantId: string, cursor: string | undefined, size: number) {
  const page = await client.send(
    new QueryCommand({
      TableName: TABLE,
      KeyConditionExpression: 'pk = :pk AND begins_with(sk, :type)',
      ExpressionAttributeValues: { ':pk': `TENANT#${tenantId}`, ':type': 'ORDER#' },
      ScanIndexForward: false,
      Limit: clampPageSize(size),
      ExclusiveStartKey: cursor ? decodeCursor(cursor, tenantId) : undefined,
    }),
  )
  return {
    items: page.Items ?? [],
    cursor: page.LastEvaluatedKey ? encodeCursor(page.LastEvaluatedKey) : null,
    hasNextPage: page.LastEvaluatedKey !== undefined,
  }
}
```

- Encode the cursor (base64 of the key, or signed) so clients treat it as opaque. When decoding,
  check that its partition key is the caller's tenant; a cursor is input.
- The page size has a server-side maximum, as in [list-reads](../../list-reads/SKILL.md).
- `hasNextPage` comes from `LastEvaluatedKey`, never from the number of items: with a filter, a
  page can be short or empty and still have more after it.
- A job that needs many pages caps pages per run and stores the last key to resume, as in
  [bounded-iteration](../../bounded-iteration/SKILL.md).

## Key conditions and filters

A `KeyConditionExpression` decides which items DynamoDB reads. A `FilterExpression` decides which
of the read items it returns. As of 2026-12, the AWS docs say a Query "consumes the same amount of
read capacity, regardless of whether a filter expression is present", and the 1 MB page limit
applies before the filter.

```ts
// Wrong: reads the tenant's whole history to return one week.
KeyConditionExpression: "pk = :pk",
FilterExpression: "created_at BETWEEN :from AND :to",
```

```ts
// Right: the sort key holds the time, so the week is the range read.
KeyConditionExpression: "pk = :pk AND sk BETWEEN :from AND :to",
// :from = "ORDER#2026-12-11T00:00:00Z", :to = "ORDER#2026-12-18T00:00:00Z~"
```

Filtering in application code after the read (`items.filter(...)`) costs the same as a
`FilterExpression`, plus the transfer. A filter is fine when the key already bounds the range and
the filter discards a few items, such as hiding cancelled orders within one week.

When no key serves the range, add a sort key or an index that does (see
[key design](key-design.md)). Do not raise the page size or the capacity to pay for the filter.

## Scans

- Application code does not scan. A request that needs a scan needs a key or an index.
- An administrative job that is meant to read everything (a backfill, an export, a migration) may
  scan. It caps pages per run, resumes from the last key, rate-limits by consumed capacity, and
  says in a comment why it scans. A parallel scan (`Segment`, `TotalSegments`) multiplies the
  read rate; size it against the table's capacity.

## Consistency

- A Query on the base table is eventually consistent unless `ConsistentRead: true` is set;
  strong reads cost twice the read capacity.
- A Query on a GSI is always eventually consistent. As of 2026-12, `ConsistentRead: true` on a GSI
  is rejected with a `ValidationException`. A read that must see a write just made reads the base
  table by key with `ConsistentRead: true`, after the write returns; the default read on the base
  table is eventually consistent too.

## Measuring a read

Measure each access pattern at representative size, in a test or a load run, not in production
first.

- Set `ReturnConsumedCapacity: "INDEXES"` to get capacity per table and per index.
- Sum across every page: requests, `ScannedCount` (items read), `Count` (items returned), and
  `ConsumedCapacity`. Each response reports only its own page.
- `ScannedCount` far above `Count` means the key does not fit the read. Fix the key.
- Items returned and then dropped by application code count as read: compare the rows the caller
  uses with `ScannedCount`.
- Record the numbers in the pull request with the item counts they were measured at.
