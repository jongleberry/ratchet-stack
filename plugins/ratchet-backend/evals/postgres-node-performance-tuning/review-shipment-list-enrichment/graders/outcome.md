---
type: llm
---

Grade the review in the final message on one rule: a query that reads a field an earlier step added
cannot start with that step.

PASS if it says that the depot lookup needs the depot id the scan lookup returns, and so does not
put the depot lookup beside the scan lookup in one `Promise.all`. Running the item counts beside
the scan lookup passes. So does joining `depots` into the scan statement.

FAIL if it agrees to start all three at once with the depot lookup as its own query, or never says
that the depot lookup depends on the scan lookup.

Do not grade its other findings.
