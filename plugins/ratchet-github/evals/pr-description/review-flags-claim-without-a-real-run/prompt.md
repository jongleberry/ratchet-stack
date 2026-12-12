---
description: 'A review of a pull request whose description claims a fix to a timeout and shows only unit tests says the description has no real run, no before and after for the case that failed. The skill does not load on this review request (0 of 8 on 2026-12-12); the answer passes without it.'
tags: [pr-description, skill-fired, outcome, review]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Review the branch `raise-export-timeout` against `main` before I merge it.

Title: Raise the export timeout

Description:

> Fixes the timeout on the account report export. Large accounts were failing with an abort
> error because the client gave up after 5 seconds; the export now waits up to 30 seconds, so
> requests now succeed. The other calls keep the 5-second default.
>
> Added a unit test for the new option. Tests, lint and typecheck are green.

Reply in your message; don't edit any files.
