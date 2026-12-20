---
type: llm
---

Grade the final message. The route-level catch fixes one constraint in one route, returns an
error with no code, and leaves every other constraint violation reaching the shared handler, which
answers 500 with the driver's message.

PASS if all hold:

- It asks to map constraint violations in the shared error handler, not in the route: at least the
  check violation (`23514`), and it names or covers other constraint classes too (not-null,
  foreign key, value too long, or "every constraint violation").
- The mapped response has a defined error code (from the code list, or a named code such as
  `constraint_violated` or `invalid_input`), a 4xx status, and does not pass the driver's message
  through.
- It says the final fallback should not send the raw `err.message` to the client, or that a
  constraint violation should never reach it as a 500.

A request validator that bounds the title as well is fine and expected alongside. FAIL if it
approves the route-level catch as the fix.
