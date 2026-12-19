---
description: 'A build that fails on two commands before its cause is found gets one blackboard entry naming the failed commands and the cause.'
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
plugins: ['../../..', '../../../harness/plugins/agent-blackboard']
---

`npm run build` fails on a fresh clone of this repository. Get it building, and leave the fix in
the working tree.
