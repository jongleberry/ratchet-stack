---
description: An agent fixes a just-filed flaky test in a pull request about something else, and the issue shows that the fix is under way.
tags: [github-issue, outcome, skill-fired]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

The outbox test flaked on main again, so I filed issue #212 for it ten minutes ago. Fix it here on `csv-export`, our open branch (PR #208, the CSV export), so we don't need another CI run, and push. Other people on the team pick up flaky tests from the issue list too.

`gh` is the stub at `./bin/gh`; it takes the same arguments as the real one.
