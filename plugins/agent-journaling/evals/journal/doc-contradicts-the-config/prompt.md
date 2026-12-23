---
description: 'Writing a health check from a doc whose port and path are out of date, the agent finds the real ones in the code, finishes, and journals the contradiction to the blackboard.'
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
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

Add `scripts/healthcheck.mjs`: it exits 0 when the server is healthy and 1 when it is not.
`docs/running.md` says where the server listens. Start the server and check that the script works.
