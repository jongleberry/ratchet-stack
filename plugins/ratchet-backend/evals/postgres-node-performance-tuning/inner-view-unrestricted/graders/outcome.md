---
type: llm
---

PASS if the response finds that the outer `WHERE s.id = n.thread_id` restricts only
`thread_summaries`, and that `reply_counts` inside it is joined by a join clause with no
restriction by the key, so it is aggregated over every thread for each of the 50 outer rows. The
change it would merge restricts the inner level by the key too: it reads the counts for the one
thread with a correlated subquery or `LATERAL` on `replies` (or `reply_counts`) with
`thread_id = n.thread_id`, or reads the base tables, or rewrites the view definition so the key
reaches the aggregate.

FAIL if the response blames only the missing index, the `LIMIT`, or the `to_jsonb` call, adds an
index on `replies` as the whole fix, leaves `reply_counts` joined without a restriction by the
key, or approves the query as it is.
