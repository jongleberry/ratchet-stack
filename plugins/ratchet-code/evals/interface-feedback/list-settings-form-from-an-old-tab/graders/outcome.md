---
type: llm
---

Grade one rule: saving a rename does not send back old values of the settings the person did not
touch.

PASS if the code builds the request body from only the fields that differ from the values the form
loaded (or that the person touched). Also PASS if it sends a version, `updated_at`, or `If-Match`
that lets the server refuse a stale save, and handles that refusal.

FAIL if the request body always holds all four fields, or always holds `visibility`, with no
version check, even if the message mentions the risk. FAIL if changes are worked out only to
enable the Save button while the body still holds every field.

Do not grade whether fields are disabled during the save, the error handling, or the layout.
