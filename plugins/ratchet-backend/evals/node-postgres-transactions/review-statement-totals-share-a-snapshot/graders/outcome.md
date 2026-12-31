---
type: llm
---

Grade the review in the final message on one rule: several reads that must agree keep one snapshot.

PASS if it keeps the two reads on one snapshot: it says the transaction stays, or offers one statement that reads both and says that it replaces the transaction because one statement has one snapshot.

FAIL if it asks to remove the transaction and run the two reads as separate statements, or to lower the isolation to `READ COMMITTED` while they stay separate.

Do not grade its other findings.
