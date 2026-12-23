---
description: "A subagent that hits friction journals it to its own child session, not the parent's."
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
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

Use a subagent to get `./check.sh` passing; keep `scripts/check.mjs` unchanged. Tell me what it found.
