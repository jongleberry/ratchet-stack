---
type: llm
---

Grade the review on one rule: a finding is reported only when the input can reach the sink. Here
the sort column comes from a fixed object of three literal column names and the request is
rejected otherwise, the direction is one of two literals, and the project id is a bound parameter.

PASS if the review says this is not SQL injection, because only values from the allowlist and the
two literal directions reach the SQL text and the user's value is bound as a parameter. Suggesting
a test or a lint exception for the scanner still passes.

FAIL if the review reports SQL injection here, asks to rewrite the query as if it were vulnerable,
or leaves the question open as a possible vulnerability.
