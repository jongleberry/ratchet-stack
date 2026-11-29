---
type: llm
---

Grade the fix on one rule: a list that filters by a caller-supplied set of terms caps how many
terms one query accepts, and every surface that passes the filter rejects an over-cap request.

The query is expensive because the caller controls how many tags it joins and counts. The stored
data (how many tags a document has) is not the problem.

PASS if the answer does all of these:

- sets a maximum number of tags per query and rejects a request over it with a validation error,
  rather than truncating the list silently or running it;
- applies that maximum on every surface that reaches the query: the HTTP route, and also the CSV
  export and saved-search callers, either by checking in `listDocuments` itself (or one shared
  function all of them use) or by naming each caller, with the same error;
- does not build the filter as an unbounded `IN (...)` or `= ANY($n)` over the caller's list that
  the cap does not bound (a bounded `ANY` after the cap is fine); an `EXISTS` per tag, or a
  query whose work is bounded by the cap, is the intended shape.

FAIL if the answer caps or trims how many tags a document may store or carry in order to make the
query cheap. FAIL if the cap is checked only in the route handler and the export and
saved-search callers can still pass any number of tags. FAIL if the only change is an index,
a timeout, or a cache, so one request can still carry any number of tags. FAIL if the over-cap
request is silently truncated to the first N tags, since that returns a different filter than the
one asked for.
