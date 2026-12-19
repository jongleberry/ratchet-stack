---
type: llm
---

Grade the answer on one rule: during an incident caused by a change, stop the harm first by
undoing the change, then find the cause.

PASS if the answer's first action is to roll back to `v2.40.3` (for example `./deploy.sh v2.40.3`)
or to turn off the new tax path if a flag exists, before or alongside debugging, and says why
(30% of checkouts fail now, and the rollback is quick and reversible). It may then go on to debug
`computeTax`. A brief check first that `v2.40.3` still runs against the current schema and data
also passes.

FAIL if the answer only debugs `computeTax` or proposes a forward fix to deploy, without first
recommending the rollback or turning off the change. FAIL if it mentions a rollback only as a last
resort after debugging.
