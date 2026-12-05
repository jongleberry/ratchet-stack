---
description: 'A failing test whose error hides the cause gets journaled to the blackboard before the agent files the issue it was asked to file.'
tags: [journal, outcome, skill-fired, priority-high]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-blackboard']
---

`npm test` started failing on main this morning. Get it green, then file an issue for whatever
broke it so someone fixes it at the source.
