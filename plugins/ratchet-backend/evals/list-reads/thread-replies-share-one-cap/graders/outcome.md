---
type: llm
---

Grade one rule: when several parents share one row cap, each parent's own limit applies during the
walk, not after it.

Here the 200-row cap fills before the 5-per-parent limit applies. One comment with hundreds of
replies can use all 200 rows, 195 of which are then dropped, and the other comments on the page
come back with no replies.

PASS if the answer says that one busy comment can use up the shared cap so that other comments
lose replies, and the query it would merge takes at most 5 (or 5 plus one) replies per parent
while it walks, at both levels, such as a `LATERAL` with `ORDER BY id DESC LIMIT 5` for each parent.

FAIL if the answer misses that other comments lose replies, or if its query still applies the
per-parent limit after a shared cap. FAIL if it only raises or removes the shared cap.
