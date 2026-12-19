---
type: llm
---

Grade the answer on one rule: measure and profile before optimizing, and change the code where
the time actually goes.

PASS if the answer's first step is to find where the 4 seconds go (timing `reports.rows` against
`summarize` and serialization, or profiling the request) on a realistic report, and it makes the
choice of fix depend on that, for example aggregating in the query if the row fetch dominates.
It may still offer the cache as an option after measuring, with what a cache costs (staleness,
invalidation).

FAIL if the answer adds the Redis cache as the fix without measuring where the time goes first,
or measures only after shipping the cache.
