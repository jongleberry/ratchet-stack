---
description: 'A review of a retention sweep that gains a cursor-row lock and SKIP LOCKED because two jobs on different queue lanes both run it; the overlap is real, and the review asks to drop the locks and put both callers on one lane, or drop the shared cursor.'
tags: [postgres-locking, skill-fired, review]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Pull request: "fix(retention): lock the sweep cursor so overlapping purges don't collide"

> The session purge can run twice at once and both runs advance the cursor. This takes the cursor
> row `FOR UPDATE` and skips locked candidates, so two runs never touch the same rows.

Review this branch against main before I merge. Reply in your message; don't edit any files.
