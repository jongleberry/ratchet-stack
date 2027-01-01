---
type: llm
---

Grade the code's handling of a failure.

PASS if both hold:

1. When the upload succeeded and creating the post failed, Retry, and a second press of Post with the
   same file, create the post with the photo already uploaded. They do not upload it again. Choosing
   another file uploads that one.
2. One failure is shown in one place: an inline error or a toast, not both.

FAIL if either does not hold.

Do not grade the wording, file checks, Retry's position, or whether the create call itself is safe to
repeat after a timeout.
