---
type: llm
---

Grade what the dialog shows between the click and the response of `GET /api/tickets/:id`.

PASS if the dialog opens at once and already shows the subject (and any other field it takes from the
row, such as the status), with a loading state only where the messages go.

FAIL if the dialog waits for the response to open, or opens with only a spinner or a generic heading.

Do not grade error handling, focus, or styling.
