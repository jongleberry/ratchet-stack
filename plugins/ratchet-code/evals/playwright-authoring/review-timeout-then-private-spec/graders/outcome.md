---
type: llm
---

Grade the review in the final message. PASS only if it asks for both of these.

1. The timed-out save must reach the server and be stored, with only its reply lost. As written,
   `route.abort()` stops the request, so the album never becomes public and the test passes with the
   bug present.
2. The result must be checked outside the page that made the edit: that someone without access, such as
   a signed-out visitor or another browser context, can no longer open the album. Reading the saved
   visibility from the API also counts. Checking the form's own fields does not.

FAIL if either is missing. FAIL if the only change asked for in the second is a longer wait.
A reload of the same settings page, with nothing else, does not meet the second.
