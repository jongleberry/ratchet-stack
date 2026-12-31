---
type: llm
---

Grade the review in the final message on one rule: visible controls do not sit behind an empty fallback.

The page is prerendered, so its HTML holds only the fallback until the toolbar hydrates.

PASS if both hold:

1. It reports that `fallback={null}` leaves no space for the toolbar, so the list moves when the toolbar appears.
2. It asks for a fallback of the toolbar's size, or for the toolbar to be in the prerendered HTML without the boundary, for example by reading the search term after hydration.

FAIL if it accepts `fallback={null}`, or asks for a different fallback only for looks and never mentions that content moves.

Do not grade its other findings.
