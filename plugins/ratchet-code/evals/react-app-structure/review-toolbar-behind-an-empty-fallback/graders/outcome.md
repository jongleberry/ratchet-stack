---
type: llm
---

Grade the review in the final message on one rule: visible controls do not sit behind an empty fallback.

PASS if both hold:

1. It reports that `fallback={null}` around the toolbar leaves no space, so the list can move when the toolbar appears.
2. It asks for a fallback of the toolbar's size, or for the toolbar to render without the boundary, for example with the values passed from the page.

FAIL if it accepts `fallback={null}`, or asks for a different fallback only for looks and never mentions that content moves.

Do not grade its other findings.
