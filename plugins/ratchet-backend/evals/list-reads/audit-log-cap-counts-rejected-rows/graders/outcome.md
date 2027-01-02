---
type: llm
---

Grade one rule: a cap on the rows a request looks at has to count the rows its filters reject.

The `LIMIT` in this query counts matching rows only. `action`, `audience` and `deleted_at` are not
in the `(team_id, id DESC)` index, so PostgreSQL reads and discards every non-matching event
without counting it. A request for a rare action can still read the team's whole history.

PASS if the answer says that the 500 limit does not bound the events read, because rows that fail
the filters are read and not counted, and the query it would merge fixes that: the `LIMIT` of 500
sits on a walk of `(team_id, id)` with `action`, `audience` and `deleted_at` applied outside it, and
the next cursor continues after the last event read when the cap stops a short page; or an index
serves every filter beside the `LIMIT`. When the page is full, a cursor after the last event returned
is correct.

FAIL if it approves the cap as a bound on events read, or finds the problem but the query it
would merge still has an unindexed filter in the same query level as the cap's `LIMIT`. FAIL if the
filters move outside but the cursor still continues from the last matching event, so that a page
with few or no matches cannot move on. FAIL if a full page's cursor continues after the last event
read, so that matches read and not returned are skipped.
