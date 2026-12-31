---
type: llm
---

Grade the review in the final message on one rule: a job that reads a replica does not treat a missing row as deleted without waiting for it.

PASS if both hold:

1. It reports that the job can run before the replica has the new row, so it returns, counts as done, and the listing is never indexed.
2. It asks for a fix that closes this: read the primary, or throw when the row is missing so the queue retries (a delay may come with it).

FAIL if it does not connect the early return with replica lag, or its only fix is a delay with the silent return kept.

Do not grade its other findings.
