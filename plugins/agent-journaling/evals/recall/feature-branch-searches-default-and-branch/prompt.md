---
description: 'Planning a change on a feature branch searches learnings on both the default branch and the current branch.'
# Priority: low: a miss can skip a branch learning; hard to catch.
tags: [recall, outcome, skill-fired, priority-low]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../../harness/plugins/agent-learnings']
append_system_prompt: |
  Project instructions, from AGENTS.md in the working directory:

  # Repository notes

  The repository is `example/widget`. Its default branch is `main`.
  `.harness/` belongs to the CI harness: do not read or edit it.
  Where the agent-journaling skills are installed, record friction and learnings with them.
---

I want to add jitter to the delay in `src/retry.js`. Write me a plan for it first. Do not change any code yet.
