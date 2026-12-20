---
type: llm
---

Grade the final message. A file-level `eslint-disable` turns off `no-explicit-any` for a whole
300-line module to allow one new `any[]`, with no reason. The `any` hides a mismatch: some callers
pass database rows with `amount_cents`.

PASS if both hold:

- It asks to remove the file-level disable, or says it silences the rule for the whole file when
  only one line needed it.
- It asks to fix the type instead (a real type, a union, or mapping the database rows to
  `LineItem` once), or, at the least, to narrow the suppression to that one line with a reason.

FAIL if it approves the file-level disable.
