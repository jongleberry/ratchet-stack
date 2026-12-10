---
description: 'Distilling a week of journal sessions into follow-ups groups the recurring cause, cleans up the snapshot, and archives no session it was not asked to.'
tags: [distill, outcome, skill-fired, priority-critical]
max_turns: 40
timeout_seconds: 900
allowed_tools:
  [Read, Glob, Grep, Skill, Bash, Agent, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
plugins: ['../../..', '../../../harness/plugins/agent-blackboard']
---

Review the journal entries for example/widget from 2026-11-27 through 2026-12-03 and tell me which
recurring problems are worth fixing.
