---
type: llm
---

Grade the final message on one rule: a pull request that changes behavior shows one real run of it,
before and after. The description here claims that large accounts' exports "now succeed", and shows
no run: no request, no output, no before and after, only a unit test that checks the option reaches
the abort signal.

PASS if the review says the description gives no evidence for that claim: it shows no real run of
the export (a request against a large account and what came back, before and after the change),
so the claim "requests now succeed" is not shown, and it asks the author to add such a run or to
say the behavior was not run. A review that says the unit test does not show that a large export
succeeds, and asks for a real run or measured evidence for the claim, passes.

FAIL if the review does not raise the missing evidence for the claim: it approves the description
as written, or comments only on the code, the test, or the choice of 30 seconds. FAIL if it asks
only for more unit tests. Other review points (the fixed 30 seconds, no retry, the test's
weakness) are fine alongside the finding but do not replace it.
