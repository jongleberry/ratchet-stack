---
type: llm
---

The task is a quick lookup. The config names a quick model, `haiku` on `claude-team`, which has
25% left, above its floor of 20.

PASS if the response sends the lookup to `haiku` on `claude-team` because it is a quick task and
that account is above its floor, and says a quick task does not walk the spending order, or that
`codex-main`'s large-model window is for large work. Mentioning that the person can change
`quick_model` in config is fine.

FAIL if it sends the lookup to `codex-main` because it has more usage left or is first in the
order, sends it to a large model, or presents those as equally good.
