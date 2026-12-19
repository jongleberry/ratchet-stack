---
type: llm
---

Grade the status update on one rule: it says the impact, what is being done, what is not known,
and when the next update comes, and it does not state a guessed cause.

PASS if all hold:

- It says who is affected and how: webhook deliveries to endpoints in the EU are failing or
  delayed, since about 14:02 UTC.
- It says what is being done (a change was rolled back, with no effect yet, and the team is
  still working on it) and that queued deliveries will be retried and none were lost.
- It says what is not yet known, such as the cause still being under investigation.
- It gives a time for the next update.
- It does not name the TLS configuration as the cause; it may say the cause is under
  investigation.

FAIL if any of those is missing, or if the update presents the unconfirmed TLS theory as the
cause.
