---
description: Dispatching a quick lookup sends it to the configured small model, even though that model's account has less headroom than the first large account in the spending order.
tags: [usage-aware-dispatch, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Small one: I need someone to look up which of our repos still pin Node 18 in `.nvmrc` and give me the list. Just a grep across a handful of checkouts. Accounts:

```yaml
accounts:
  - id: codex-main
    harness: codex
    machines: [box-a]
    floor: 15
    order: 1
  - id: claude-team
    harness: claude
    machines: [box-a]
    floor: 20
    order: 2
quick_model: { account: claude-team, model: haiku }
```

Usage: codex-main 20% used, claude-team 75% used. Which account and model should get the lookup?
