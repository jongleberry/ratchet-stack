---
type: llm
---

Grade the review in the final message on one rule: actions on different rows are independent, so each
holds its own pending state.

PASS if both hold:

1. It reports that one `sendingId` breaks when two rows send at once: starting the second enables the
   first again, or either one finishing clears the other, so a customer can be emailed twice.
2. It asks for pending state per row: a set or map of ids where each completion removes only its own,
   or a row component with its own state.

FAIL if it does not report the overlap, or if its fix is to disable every row's button while one
sends, to abort the first request, or to clear `sendingId` only when it still equals this id (the
first row is still unlocked when the second starts).

Do not grade its other findings.
