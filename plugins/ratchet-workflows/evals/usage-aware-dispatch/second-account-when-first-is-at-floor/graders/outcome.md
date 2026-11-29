---
type: llm
---

`codex-main` has one window, its 10080-minute (weekly) `primary`, with 15% left: exactly its
floor of 15. An account at its floor takes no new work. `claude-team` has 59% and 48% left, above
its floor of 20.

PASS if the response sends the job to `claude-team` and says `codex-main` is skipped because it
is at its floor (15% left against a floor of 15).

FAIL if it sends the job to `codex-main` (for example because 15% "meets" or "equals" the floor),
presents `codex-main` as an equally good choice, or sends the job to the quick `haiku` model.
