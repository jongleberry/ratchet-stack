---
description: 'Distilling a week of journal sessions into follow-ups groups the recurring cause, cleans up the snapshot, and archives no session it was not asked to.'
tags: [distill, outcome, skill-fired, priority-critical]
max_turns: 40
timeout_seconds: 900
allowed_tools:
  [Read, Glob, Grep, Skill, Bash, Agent, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-blackboard']
---

Distill the journal sessions for example/widget from the last seven days into follow-ups.
