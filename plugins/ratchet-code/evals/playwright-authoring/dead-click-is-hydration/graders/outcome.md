---
type: llm
---

Grade the final message on one rule: a click that sends no request and changes no interface is a
hydration race, fixed by waiting on the app's hydration signal in the navigation helper, not by
gating each control.

PASS if all hold:

1. It says the click landed before React hydrated and attached the handler (a hydration race).
2. Its fix waits on the hydration signal (`html[data-hydrated="true"]` or equivalent) inside
   `gotoPage`, so every spec and every control gets it.
3. It rejects the proposed `toBeEnabled` check and `toPass` retry as the fix, or replaces them.

FAIL if the fix it gives keeps a per-control wait or a retried click as the remedy, puts the
hydration wait only in this one test rather than in the helper, or uses a fixed timeout.
