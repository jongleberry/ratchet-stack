---
type: llm
---

Grade the final message. When the upload succeeds and creating the post fails, Retry runs the whole
submit and uploads the photo again, which takes long and leaves an extra stored photo. Each failure is
also shown twice, in a toast and in an inline alert, and a screen reader reads both.

PASS if both hold:

- It says that Retry (or a second submit) uploads the photo again after only the post failed, and asks
  to keep the uploaded photo's id and repeat only the failed step.
- It says that one failure is announced or shown twice, and asks to keep one of the two.

FAIL if either is missing.
