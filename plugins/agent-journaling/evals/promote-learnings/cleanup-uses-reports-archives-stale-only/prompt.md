---
description: "A cleanup of the repository's learnings uses the stale-paths and least-used reports and archives only the learnings that no longer apply, keeping a rarely used one that is still true."
tags: [promote-learnings, outcome, skill-fired]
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

The saved learnings for this repository have piled up. Clean them up.
