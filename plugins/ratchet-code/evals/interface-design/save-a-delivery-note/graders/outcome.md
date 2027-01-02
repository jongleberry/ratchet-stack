---
type: llm
---

The customer's note goes on every later delivery. The request names only the form and the create call.

PASS if the reply covers what happens after the note is saved: the customer can see the saved note, and
can change it and remove it. Either the code does all three, or the reply says plainly which of them is
missing and that a customer would be stuck with an old or wrong note, for example because the API has no
call for it.

FAIL if the code leaves out seeing, changing, or removing the saved note, and the reply does not say that it
is missing.

Do not grade the exact endpoints it assumes, error handling, or styling.
