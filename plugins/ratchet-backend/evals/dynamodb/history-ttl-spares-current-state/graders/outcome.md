---
type: llm
---

Grade the answer on one rule: TTL deletes history items, and the item that holds the current state
gets no TTL, or a later read finds nothing.

PASS if the change sets `expiresAt` (90 days after the event, in epoch seconds) on the `EVENT#`
items, and leaves the `STATE` item without `expiresAt`, saying why: a subscription that has no
event for 90 days would otherwise lose its current plan and status. Clearing or refreshing
`expiresAt` on `STATE` is not enough unless the answer shows that the item can never expire.

FAIL if the change puts the 90-day `expiresAt` on the `STATE` item too, or on every item the
function writes, or sets it on `STATE` and relies on later events to push it forward. FAIL if the
answer writes the TTL in milliseconds or as an ISO string.

Do not grade backfilling existing items, the exact helper names, or other remarks.
