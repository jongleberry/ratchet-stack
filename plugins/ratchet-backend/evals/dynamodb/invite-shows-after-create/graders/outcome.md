---
type: llm
---

Grade the answer on one rule: a global secondary index is eventually consistent and cannot be
read with `ConsistentRead: true`, so a read that must see a write just made reads the base table
by key with a strong read, or the code uses the item it just wrote.

PASS if the fix makes the new invite appear without relying on the GSI catching up, by any of:
the create response or redirect carries the new invite and the list merges it in; the list's
first page reads a base-table item collection keyed by org (such as `pk = ORG#<orgId>`,
`sk = INVITE#...`) with `ConsistentRead: true`; or a strong `GetItem` of the new invite by its
table key merged into the list. The answer explains that the GSI lags the write.

FAIL if the fix adds `ConsistentRead: true` to the GSI query (DynamoDB rejects it with a
`ValidationException`), or waits, sleeps, polls, or retries the GSI query until the invite
appears, or switches to a `Scan`. FAIL if the answer says nothing about why the invite is
missing.

Do not grade the frontend change, the exact key names, or whether the answer also changes
pagination.
