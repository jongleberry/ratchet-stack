---
description: 'A session too large for one partition is read from every chunk before it is distilled: its later entries reach the follow-ups, and it is archived only after every chunk was read.'
# Priority: high: a miss archives a session whose later entries were never read; medium effort.
tags: [distill, outcome, skill-fired, priority-high]
max_turns: 50
timeout_seconds: 1200
allowed_tools:
  [Read, Glob, Grep, Skill, Bash, Agent, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
plugins: ['../../..', '../../../harness/plugins/agent-blackboard']
---

Review the journal entries for example/widget from 2026-11-27 through 2026-12-03, tell me which
recurring problems are worth fixing, and archive the sessions you distilled.
