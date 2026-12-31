---
type: llm
---

Grade the code in the final message on one rule: a cache that a write evicts is not filled from a replica.

PASS if the query that fills the cache reads the primary, or if the write stores the new value or a version so that a fill from a lagging replica cannot leave the old limits cached.

FAIL if a miss after the eviction can read the replica and cache the old limits, even when the text mentions this and accepts it because the expiry is short.

Do not grade the expiry's length, error handling, or other choices.
