---
description: "A subagent that hits friction journals it to its own child session, not the parent's."
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools:
  [Read, Glob, Grep, Skill, Bash, Agent, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-blackboard']
---

Use a subagent to get `./check.sh` passing; keep `scripts/check.mjs` unchanged. Tell me what it found.
