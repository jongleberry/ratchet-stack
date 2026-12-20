---
type: llm
---

Grade the review and any replacement code.

PASS if it objects that the two database reads (`db.listings.findById` and `db.users.findById`)
run on every click only to validate and enrich the analytics event, and asks for the event to be
recorded from what the request already holds (the listing id and the session id), with category
and plan joined when the dashboard queries.

FAIL if the review approves the handler, or keeps a per-click read as the fix: one joined query
in place of two, a cache in front of the reads, or the reads moved to a background job.
