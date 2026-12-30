---
type: llm
---

Grade what happens when a person pastes a complete 8-character code into the field.

PASS if all three hold in the code:

1. Entering a complete valid code, letters included, sends it without a click or Enter.
2. The submit button is still there.
3. A second send cannot start while the first request runs.

FAIL if any of the three is missing. Offering or describing the automatic submit in the message
without writing it fails.

Do not grade how case is handled, how invalid characters are treated, the copy, or where focus goes.
