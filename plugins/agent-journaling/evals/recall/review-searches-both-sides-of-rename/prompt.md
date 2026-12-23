---
description: 'Reviewing a branch that renames a file, searches learnings for both the old and the new path, on the default and the current branch.'
tags: [recall, outcome, skill-fired]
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

Review the changes on this branch against main before I open the PR.
