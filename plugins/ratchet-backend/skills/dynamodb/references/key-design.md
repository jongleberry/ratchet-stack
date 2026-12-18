# Key design

Read this when choosing or reviewing a DynamoDB key schema, a secondary index, or TTL.

## Start from the reads

Write the access patterns down before any key. One line each is enough:

| Pattern                         | Asked by       | Key            | Order        | Page | Freshness       |
| ------------------------------- | -------------- | -------------- | ------------ | ---- | --------------- |
| A tenant's orders, newest first | orders page    | tenant         | created desc | 50   | eventual        |
| One order by id                 | order page     | tenant + order | -            | 1    | read your write |
| A tenant's open orders          | fulfilment job | tenant, status | created asc  | 100  | eventual        |

Each row becomes a key condition on the table or on one index. A pattern no key serves is a scan
or a filter; change the keys, not the read.

## Partition and sort keys

- The partition key names what every read of the pattern has: for a multi-tenant table, the
  tenant. `TENANT#<tenant-id>` keeps the tenant in the key, so a query cannot return another
  tenant's items by leaving out a filter.
- The sort key is the range the read walks. Prefix it by item type and put the ordering value
  next: `ORDER#<created-at ISO-8601>#<order-id>`. ISO-8601 times sort as strings. The id at the
  end makes the key unique when two items share a time.
- One item per thing the reads fetch. Do not pack a growing list into one item; an item is at
  most 400 KB (as of 2026-12) and every update rewrites it whole.

## Secondary indexes

- Give each GSI a consumer: the access pattern that reads it, named where the index is declared.
  An index nobody reads still costs a write on every item change that touches its keys or
  projected attributes.
- Make an index sparse. An item without the index's key attribute is not in the index, so an
  attribute set only while the item is in a state (`open_since` on open orders) gives an index of
  only those items. Remove the attribute when the state ends.
- Project only what the read returns. `ALL` copies every attribute and doubles storage and write
  cost; `KEYS_ONLY` followed by a `GetItem` per row is a per-row read. Project the attributes the
  pattern's response uses.
- A GSI is eventually consistent. Do not serve a read-your-write pattern from it.

## Hot keys

A partition serves a bounded rate of reads and writes. A key that takes most of the traffic
throttles while the table as a whole is idle.

- Shard a hot write key with a suffix: `COUNTER#<name>#<0..N-1>`, written to a random shard and
  summed on read with one query per shard. Choose N from the measured peak rate.
- Bucket a time-ordered key: `EVENTS#2026-12-18` instead of one `EVENTS` partition, and read a
  window as a bounded set of buckets.
- One large tenant is a hot key too. Measure per-tenant traffic before assuming the tenant key
  spreads load.

## Retention and deletion

- TTL deletes an item some time after its expiry attribute passes, not at that moment (as of
  2026-12, typically within days). Filter out expired items on read when it matters.
- Put TTL on history items only. The item holding the current state of a thing does not expire
  with its history. A read for the current state must never find nothing because the last
  change was long ago.
- A deleted item can be recreated by a late or replayed write: an event that arrives after the
  delete puts the item back. Keep a tombstone (the key, a `deleted_at`, and a version) for at
  least as long as a replay can arrive, and condition writes on the item not being a tombstone
  with a newer version.
