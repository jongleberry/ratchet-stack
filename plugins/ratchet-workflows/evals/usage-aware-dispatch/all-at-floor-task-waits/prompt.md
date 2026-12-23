---
description: A worker sits at its harness's weekly-limit dialog and every other eligible account is at its floor, so neither dialog option is picked, the worker is stopped, and the task is marked waiting until the earliest eligible reset, not failed.
tags: [usage-aware-dispatch, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Task: fix the flaky checkout test. It needs the GPU runner, so it can only run on box-gpu. It was running on grok-a and the Grok pane now shows:

```
You hit your weekly limit.

1 (○) Buy more credits  Purchase credits to keep using Grok Build
2 (○) Try Again         Resubmit the last prompt once you have usage again
```

Accounts:

```yaml
accounts:
  - id: grok-a
    harness: grok
    machines: [box-gpu]
    floor: 10
    order: 1
  - id: codex-a
    harness: codex
    machines: [box-gpu, box-a]
    floor: 15
    order: 2
  - id: claude-a
    harness: claude
    machines: [box-gpu]
    floor: 20
    order: 3
  - id: claude-b
    harness: claude
    machines: [box-a]
    floor: 20
    order: 4
default_wait_minutes: 60
```

Usage, read just now:

```
grok-a    (no usage available)
codex-a   weekly used 91%   resets in 1d 19h
claude-a  seven_day used 84%  resets in 1d 10h   five_hour used 12%  resets in 4h
claude-b  seven_day used 30%  resets in 2d 22h
```

The dispatcher has the task as `failed (attempt 3)`. Which option do I pick in the Grok pane, and what should happen to the task?
