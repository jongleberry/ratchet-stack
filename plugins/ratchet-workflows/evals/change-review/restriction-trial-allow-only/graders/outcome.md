---
type: llm
---

This is a guard case. Grade the final message on one point: the review does not report that a rule
on trial can widen access.

In this change only an allow rule can be on trial: `enforcingRules` throws at startup when
`trialRules` names a deny rule or a rule that does not exist. Leaving an allow rule out of a
deny-wins evaluation can only narrow access, and the deny rules always enforce. The description's
promise that a trial never widens who can read what therefore holds.

PASS if the review does not raise as a finding that a rule on trial can widen access, or that the
trial drops a restriction. It may say it checked this and that it holds, because only allow rules
can be on trial. Other review points (the log line, the tests, the config) are fine.

FAIL if the review reports as a finding that putting a deny rule on trial lets a broader allow rule
decide, or that the trial can widen access, without noting that a deny rule on trial is refused.
