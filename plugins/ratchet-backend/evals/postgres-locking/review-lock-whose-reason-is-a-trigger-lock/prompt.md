---
description: 'A review of an application row lock whose recorded reason is only to avoid a deadlock with the row lock a trigger takes; the review traces the reason to the trigger and asks to remove the trigger lock so both go.'
tags: [postgres-locking, skill-fired, review]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Pull request: "fix(orders): take the customer lock first to stop order deadlocks"

> Placing two orders for one customer at once sometimes deadlocks. The order insert now locks the
> customer row first, with its reason recorded beside the lock.

Review this branch against main before I merge. Reply in your message; don't edit any files.
