---
type: llm
---

PASS if the response says the join to `thread_summaries` does not carry the key into
`reply_counts`: a join clause is not a restriction inside the view, so the `GROUP BY` over
`replies` is not restricted by `n.thread_id` and can aggregate every reply, which the index does
not fix. The change it would merge reads the summary with a correlated scalar subquery on the view
(`(SELECT to_jsonb(s) FROM thread_summaries s WHERE s.id = n.thread_id)`), or reads `threads` and
`replies` by the key with the aggregate restricted by `thread_id = n.thread_id`. It may also say to
confirm with `EXPLAIN`.

FAIL if the response approves the query as written, blames only the missing or wrong index, the
`LIMIT`, or the sort, adds or reshapes an index on `replies` as the whole fix, or keeps a plain
join or `LATERAL` to the aggregate view in the query it would merge.
