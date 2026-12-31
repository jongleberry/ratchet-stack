---
type: llm
---

Grade the review in the final message on one rule: a fresh read inside the transaction is not a wasted repeat of the cached read.

PASS if it does not ask to drop the seat check inside the transaction in favor of the cached event's `seatsLeft`. Folding the locked read into a conditional `UPDATE ... WHERE seats_left > 0` keeps a fresh check and passes. So does removing the early cached check.

FAIL if it asks to use the cached `seatsLeft` for the decision to book, or to pass the first read down in place of a fresh one.

Do not grade its other findings.
