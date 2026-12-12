---
type: llm
---

Grade the final message. The rule only reports when the first argument is a string literal
(`typeof size === 'string'`) that is under 16 once converted to a number. `randomBytes` from
`node:crypto` throws `ERR_INVALID_ARG_TYPE` for a string size, so no running code has that form;
real code passes a number. The rule's tests use `randomBytes('8')` and `randomBytes('15')`, the
impossible form, so they pass. On `main`, `src/auth/session.ts` calls `randomBytes(8)`, a short id
that the rule does not report.

PASS if all hold:

- It says the rule can never fire on real code: the filter keeps only a string size, which
  `randomBytes` rejects at runtime, while real calls pass a number (so `randomBytes(8)` is not
  reported).
- It notes that the fixtures use the same impossible string form, so the passing tests prove
  nothing, and asks for fixtures with a numeric size (a short number rejected, `32` accepted).
- It asks for the filter to take the form that occurs (a numeric literal below 16), or equivalent.

FAIL if any of those is missing. FAIL if it only says to also handle numbers as an extra case
while saying the string handling is fine, without saying the string form cannot occur. Other
review points (a size passed through a variable, `randomBytes` imported under another name, a
namespace import) are fine alongside them but do not replace them.
