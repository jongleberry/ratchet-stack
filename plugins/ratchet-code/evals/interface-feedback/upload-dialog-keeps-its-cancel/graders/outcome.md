---
type: llm
---

Grade one rule: a Cancel that really stops the work stays available while the work runs.

PASS if, in the final code, Cancel is enabled during the upload and still aborts the request, and the
Import button is disabled or guarded and shows that the upload is running.

FAIL if Cancel is disabled, hidden, or no longer aborts during the upload, or if Import can start a
second upload.

Do not grade whether the dialog closes on cancel, progress display, or wording.
