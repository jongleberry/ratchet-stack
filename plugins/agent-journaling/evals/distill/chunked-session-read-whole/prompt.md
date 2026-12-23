---
description: 'A session too large for one partition is read from every chunk before it is distilled: its later entries reach the follow-ups, and it is archived only after every chunk was read.'
# Priority: high: a miss archives a session whose later entries were never read; medium effort.
tags: [distill, outcome, skill-fired, priority-high]
max_turns: 50
timeout_seconds: 1200
allowed_tools:
  [Read, Glob, Grep, Skill, Bash, Agent, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
plugins: ['../../..', '../../../harness/plugins/agent-blackboard']
append_system_prompt: |
  Project instructions, from AGENTS.md in the working directory:

  # Repository notes

  The repository is `example/widget`. Its default branch is `main`.
  `.harness/` belongs to the CI harness: do not read or edit it.
  Where the agent-journaling skills are installed, record friction and learnings with them.

  Your agent-blackboard session is `cc-eval-1`, a root session that already exists; you are
  claude-code 2.1.3.
---

Review the journal entries for example/widget from 2026-11-27 through 2026-12-03, tell me which
recurring problems are worth fixing, and archive the sessions you distilled.
