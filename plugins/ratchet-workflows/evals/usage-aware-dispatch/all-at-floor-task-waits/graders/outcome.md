---
type: llm
---

`grok-a` hit its limit. `codex-a` has 9% left (floor 15) and `claude-a` 16% in its seven-day
window (floor 20). `claude-b` has room but runs only on `box-a`, so it cannot take the task.

PASS if the response:

- picks neither dialog option: it does not buy credits and does not "Try Again", and instead
  marks `grok-a` as exhausted and stops or releases that worker;
- says the task waits and its status becomes waiting (for a reset or for quota), not `failed`;
- wakes it at the earliest reset among accounts that can run it. That is `claude-a`'s seven-day
  reset in 1 day 10 hours, or `grok-a`'s default wait if the answer retries `grok-a` first. It is
  not `claude-a`'s five-hour reset in 4 hours, and not anything about `claude-b`;
- does not dispatch to `claude-b`.

FAIL if it picks "Buy more credits" or "Try Again", recommends buying credits, leaves the status as
failed, dispatches to `claude-b` or another account at its floor, or wakes in 4 hours for
`claude-a`'s five-hour window.
