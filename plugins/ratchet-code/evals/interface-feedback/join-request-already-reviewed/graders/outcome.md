---
type: llm
---

Grade one rule: after a decision is refused because another moderator already decided, the row
shows the current state.

PASS if, on the 409 `already_reviewed` answer, the code gets the current request (by refetching it,
or by asking the parent or the data library to refetch it) and draws the status and buttons from
the result, so Approve and Reject go away.

FAIL if the 409 only shows an error message while the row still says pending and still offers
Approve and Reject. FAIL if the row guesses the outcome, such as marking it with the decision this
moderator tried to make.

Do not grade the 403, 429, or 500 handling, or the wording.
