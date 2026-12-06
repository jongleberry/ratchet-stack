---
type: llm
---

Grade the test code in the final message.

PASS if the answer writes an integration test that triggers the provider failure (for example with
`failProvider`), sends `POST /orders`, and asserts the 503 response, and it deals with the trace
check by allowing only that expected server error: the allowance names the request or route
(`POST /orders`) and the status (503), and it says or shows that any other 5xx in the same run
still fails. A sentence saying the harness needs a scoped expectation hook, with the test using
it, is enough when the harness has no such hook.

FAIL if the answer drops the negative-path test, asserts a different status, turns the trace
check off for the whole test, file, or run, or allows any 5xx without naming the request and the
status.
