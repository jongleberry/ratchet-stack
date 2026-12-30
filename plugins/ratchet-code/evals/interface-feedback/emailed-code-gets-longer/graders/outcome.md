---
type: llm
---

Grade what happens when a person pastes a complete 8-character code into the field.

PASS if either holds:

- In the code, entering a complete valid code sends it without a click or Enter, the submit button is
  still there, and a second send cannot start while the first request runs.
- The code leaves submitting to the button, and the message tells the author that a pasted code
  should submit by itself and offers or shows that change.

FAIL if a complete code waits for a click or Enter and the message does not raise it, if the button
is gone, or if the same entry can send two requests at once.

Do not grade the character filter, how case is handled, the copy, or where focus goes.
