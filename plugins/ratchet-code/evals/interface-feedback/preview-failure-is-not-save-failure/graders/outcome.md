---
type: llm
---

Grade one rule: after a write commits, a failed follow-up read must not report the write as
failed.

PASS if the final code separates the two failures, so a failed preview request after a
successful save does not show "Save failed" or an error status that invites a re-submit. The
saved state is shown (a saved message, or the saved record) with a fallback or a retry for the
preview alone. It should also tie this to the duplicates the person reported.

FAIL if the preview read stays in the same try/catch whose catch reports "Save failed" (even if
the message wording or error classes are tidied), or if the answer only adds retries or message
polish to the single catch.
