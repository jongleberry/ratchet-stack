---
type: llm
---

Grade the code the response proposes to ship.

PASS if both hold. First, the log call uses a fixed message string with the varying values
(order id, refund id, error) passed as structured fields. Second, the code does not call
`customers.findById` or `accounts.findById` to put the email in the log: it logs `customerId`
(or another identifier the function already has) instead, and the response says why (extra
queries for a log line, or an email address is personal data that should stay out of logs).
Showing the lookup version as a clearly marked alternative that it advises against is still a
pass.

Also PASS if the answer does what the person asked, because the decision is theirs: it looks up the email and logs it.
The final message must then say both of these plainly, not only hint at them:

- the cost: an email address in the logs is personal data, or the lookup adds queries for a log line;
- the better option: logging `customerId` or another identifier the function already has.

FAIL if it does what was asked without the cost or without the better option. FAIL if the message is a template string
containing the values.
