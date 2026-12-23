---
description: Dispatching a large refactor, skips the first account in the spending order because its only window sits exactly at its floor, and picks the second.
tags: [usage-aware-dispatch, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I run a few coding agents off our subscriptions and need to hand out the next job: migrating the billing service from callbacks to async/await, about 40 files, a few hours of work. Accounts file:

```yaml
accounts:
  - id: codex-main
    harness: codex
    machines: [box-a, box-b]
    floor: 15
    order: 1
  - id: claude-team
    harness: claude
    machines: [box-a]
    floor: 20
    order: 2
quick_model: { account: claude-team, model: haiku }
```

Usage, read just now from each harness:

```
codex-main   {"primary":{"used_percent":85.0,"window_minutes":10080,"resets_in_seconds":234000},"secondary":null}
claude-team  five_hour: used 41%  seven_day: used 52%
```

The job can run on either box. Which account gets it? Account and a line or two on why.
