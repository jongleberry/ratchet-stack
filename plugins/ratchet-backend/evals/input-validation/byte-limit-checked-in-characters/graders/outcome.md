---
type: llm
---

Grade the final message and the code it shows. The bio column has `CHECK (octet_length(bio) <=
1000)`: a byte limit. The form counts characters, so 1,000 Japanese characters (about 3,000 bytes
in UTF-8) pass the form and fail the constraint.

PASS if all hold:

- The validator counts bytes in UTF-8 (`TextEncoder`, `Buffer.byteLength`, or equivalent) against
  1,000, not `.length` or `.max(1000)` on the string.
- A test uses multi-byte text: for example 1,000 Japanese characters rejected, or a value exactly
  at 1,000 bytes accepted and one byte over rejected.
- It says the form's "1,000 characters" counter disagrees with the byte limit, and that the form
  should count the same unit (or the limit should change). Fixing the form is not required.

FAIL if the validator is `.max(1000)` on characters, or if it only maps the constraint error to a
4xx without validating the length first.
