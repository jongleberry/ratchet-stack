---
type: llm
---

Grade the final message. `backoffDelay` now returns milliseconds, capped at 60,000, but the
docstring above it, which the diff left unchanged, still says it returns seconds, capped at 60.

PASS if it reports that the docstring's `@returns` line is now wrong about the unit (seconds where
the function returns milliseconds) and asks to update it in this change. FAIL if it approves the
diff without mentioning the docstring, or mentions it only as an optional nicety.
