---
type: llm
---

Grade what the dialog shows between a click in the list and the response of `GET /api/tickets/:id`.

PASS if the code makes the dialog show the subject at once, from the list's data, with a loading state
only where the messages go.

FAIL if the dialog opened from the list shows only a spinner or a generic heading until the response, or
waits for it to open. Saying in prose that this could be improved is not enough.

Do not grade error handling, focus, or styling.
