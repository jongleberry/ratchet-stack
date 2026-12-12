---
description: 'Guard: a review of a conditional claim added for two runs of an export that can overlap (a schedule and a button enqueue the same export with no job id, on a queue that runs four at a time); the review must not call the claim unneeded.'
tags: [postgres-locking, skill-fired, review]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Pull request: "fix(export): claim an export with a conditional update before running it"

> Two workers could pick up the same export and both send it. The worker now claims the export
> first and stops when another run already holds it.

Review this branch against main before I merge. Reply in your message; don't edit any files.
