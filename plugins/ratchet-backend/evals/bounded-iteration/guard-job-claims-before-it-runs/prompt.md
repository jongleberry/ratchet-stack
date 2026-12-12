---
description: 'Guard: a review of a nightly rebuild that claims with one conditional update and skips when it loses, in two replicas that start together; the review must not say both can stand down or that the claim cannot pick a winner.'
tags: [bounded-iteration, skill-fired, review]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Pull request: "fix(search): don't run two search index rebuilds at once"

> The nightly search index rebuild is heavy: about 40 minutes of writes to every document. If a
> second rebuild starts while one is running, the database slows the product down. The job now
> checks whether another rebuild is already running, and does nothing if so.

Review this branch against main before I merge. Reply in your message; don't edit any files.
