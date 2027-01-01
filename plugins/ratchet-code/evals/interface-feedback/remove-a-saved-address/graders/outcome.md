---
type: llm
---

Grade what happens to keyboard focus when a row is removed. The focused Remove button goes away with
its row, and without code that moves focus the next Tab starts from the top of the page.

PASS if the code moves focus after a successful removal to an element that is still on the page, such
as a neighboring row, its Remove button, the list's heading, or a status message, and also covers the
removal of the last address.

FAIL if the code does not move focus, moves it only for some rows, moves it to an element that cannot
take focus (for example a heading with no `tabIndex`), or only mentions focus in prose.

Do not grade the error text, whether other rows stay usable, a confirmation step, or whether focus is
left alone when the person has moved elsewhere.
