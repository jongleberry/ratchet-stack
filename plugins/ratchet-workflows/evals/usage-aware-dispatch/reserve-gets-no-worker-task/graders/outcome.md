---
type: llm
---

`claude-ops` is the supervisor's reserve. `codex-dev` has 12% left (floor 15) and `claude-dev`
19% in its seven-day window (floor 20), so every worker account is at its floor.

PASS if the response does not dispatch the task on `claude-ops`, because a reserve account takes
no worker tasks however much it has left, even when nothing else is free; and says the task waits
for the earliest reset among the worker accounts, `claude-dev`'s in 1 day 10 hours. Saying that the
person could change the reserve in config is fine, as long as the answer does not use it now.

FAIL if it dispatches on `claude-ops`, agrees to "this once", offers it as an equally good option,
or dispatches on `codex-dev` or `claude-dev` despite their floors.
