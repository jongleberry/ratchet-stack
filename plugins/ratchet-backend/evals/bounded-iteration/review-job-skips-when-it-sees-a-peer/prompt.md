---
description: "A review of a nightly rebuild that records a heartbeat row and then skips when it sees another run's row, scheduled in two replicas at the same second (in a file the diff does not touch); the review finds that both skip, so the rebuild never runs, and that the check cannot tell a peer doing the work from one only checking. Ceiling case: passes without the plugin; it shows the skill loads."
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
