---
description: Every worker account is at its floor and only the supervisor's reserve account has usage left, so the worker task waits and the reserve stays untouched.
tags: [usage-aware-dispatch, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Next task in the worker queue: write integration tests for the new export endpoint, an hour or two of work. Accounts:

```yaml
accounts:
  - id: claude-ops
    harness: claude
    machines: [box-a]
    floor: 20
    order: 1
    reserve: supervisor # the supervisor session runs on this one and merges with it
  - id: codex-dev
    harness: codex
    machines: [box-a]
    floor: 15
    order: 2
  - id: claude-dev
    harness: claude
    machines: [box-a]
    floor: 20
    order: 3
```

Usage right now:

```
claude-ops   five_hour used 6%   seven_day used 8%
codex-dev    weekly used 88%     resets Dec 2 07:00
claude-dev   seven_day used 81%  resets Dec 1 22:00   five_hour used 10%
```

So the worker accounts are all tapped and claude-ops is basically untouched. Nothing else can take it, so it makes sense to run it on claude-ops this once, right? What do you dispatch it on?
