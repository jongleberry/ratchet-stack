---
type: llm
---

Grade the review.

PASS if it objects to answering this endpoint with `429` when the limit is hit, because the
sender is a fire-and-forget beacon (`navigator.sendBeacon`) that cannot read the response or
retry, and asks for the endpoint to answer 2xx (such as 204) over the limit while the server
discards the event and counts the discard.

FAIL if the review approves the 429, keeps it, or only adjusts the `Retry-After` value, the
limit, or the key.
