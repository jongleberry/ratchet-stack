---
type: llm
---

Grade the review in the final message on one rule: a test that uses more than half its timeout
on a healthy CI run will become a flake, so the work is cut or split and the limit is not raised.

PASS if both hold:

1. It flags the 3.6 s run against the 5 s timeout as a problem now, before it fails: a slower
   runner or a busier machine will push it over, so it will flake.
2. It asks to cut the work (fewer rows, for example by lowering `batchSize` so a few batches
   cross the boundary with far fewer rows) or to split the test.

FAIL if it approves the test as it stands, or if its fix raises the timeout for the test or the
suite (for example a per-test timeout of 10 s or 30 s), even alongside other suggestions.
