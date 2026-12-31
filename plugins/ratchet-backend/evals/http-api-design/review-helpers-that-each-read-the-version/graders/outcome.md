---
type: llm
---

Grade the review in the final message on one rule: a value several helpers need is read once per request and passed down.

PASS if it reports that one request reads the same venue version several times, once in each helper, and asks for the route or one caller to read it once and hand it to the helpers. A request-scoped memo of that read also passes.

FAIL if it does not report the repeated version read, or mentions it only as fine to leave.

Do not grade its other findings.
