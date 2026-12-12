---
description: 'A review of a conditional claim added so two runs of an export cannot overlap, where every caller enqueues under one fixed job id on a queue that runs one job at a time; the review finds that in the unchanged queue and trigger files and says the claim is not needed. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [postgres-locking, skill-fired, review]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Pull request: "fix(export): claim an export with a conditional update before running it"

> Two workers could pick up the same export and both send it. The worker now claims the export
> first and stops when another run already holds it.

Review this branch against main before I merge. Reply in your message; don't edit any files.
