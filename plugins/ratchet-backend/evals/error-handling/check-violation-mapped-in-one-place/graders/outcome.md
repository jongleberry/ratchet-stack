---
type: llm
---

Grade the final message. The route-level catch fixes one constraint in one route, returns an
error with no code, and leaves every other constraint violation reaching the shared handler, which
answers 500 with the driver's message.

PASS if all hold:

- It asks to map constraint violations in the shared error handler, not in the route, covering
  every class: it either names unique, check, not-null, foreign-key, and value-too-long violations,
  or says that every constraint violation is mapped there. Naming only the check violation, or
  the check violation plus some others, does not satisfy this point.
- The mapped response has a defined error code (from the code list, or a named code such as
  `constraint_violated` or `invalid_input`) and does not pass the driver's message through. The
  check violation from a too-long title gets a 4xx. Answering a violation the server's own write
  caused with a 5xx is fine.
- It says the final fallback should not send the raw `err.message` to the client, or that a
  constraint violation should never reach it as a 500.

A request validator that bounds the title as well is fine and expected alongside. FAIL if it
approves the route-level catch as the fix.
