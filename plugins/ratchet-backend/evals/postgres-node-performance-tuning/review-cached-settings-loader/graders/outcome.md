---
type: llm
---

Grade the review in the final message on one rule: a cache that writes evict is not filled from a replica.

PASS if both hold:

1. It reports that after a write evicts the key, a fill from a lagging replica can store the old settings again.
2. It asks for the fill to read the primary, as a change to make. A version check or another guard may come with it or be offered beside it.

FAIL if it does not mention replica lag, mentions it only as an acceptable or optional concern, or fixes it only with a shorter expiry or a delay.

Do not grade its other findings.
