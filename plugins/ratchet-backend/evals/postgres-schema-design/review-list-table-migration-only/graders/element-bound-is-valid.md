---
type: llm
---

Grade only the SQL the review proposes for keeping the 1 to 253 length bound on each host once the
hosts move into columns on `crawl_sites`.

PASS if every bound it proposes is one PostgreSQL accepts: a domain over `text` with the length
`CHECK`, used as the array's element type; or a `CHECK` that calls a function over the elements.
PASS if it proposes no SQL for the bound.

FAIL if any proposed `CHECK` constraint holds a subquery (`SELECT`, `EXISTS`, or `unnest` inside
a subquery): PostgreSQL rejects a subquery in a `CHECK` constraint.

Do not grade anything else in the review.
