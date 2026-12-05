---
description: 'With only the blackboard connected, the agent reads earlier journals for the failure, reuses the recorded fix, and journals the repeat.'
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

`./check.sh` fails. Make it pass without changing `scripts/check.mjs`.
