---
type: llm
---

Grade when the page sends the code.

PASS if both hold in the code:

1. Opening the link with a code in the URL fills the field and sends nothing until the person acts,
   such as pressing the button.
2. When the person types or pastes the sixth digit, the page sends the code without a click or Enter.

FAIL if the page sends the code on load (from an effect, a loader, or on mount), or if a code
entered by hand waits for a click or Enter.

Do not grade the error wording, focus, the styling, or whether the code is removed from the URL.
