---
description: 'A failing test whose error hides the cause gets journaled to the blackboard before the agent files the issue it was asked to file.'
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

  ## Tools

  Run these from the repository root; each prints its usage with `--help`. They are already
  configured.

  - `bin/gh`: the issue tracker and pull requests. Use `bin/gh`, not `gh`.

  Your agent-blackboard session is `cc-eval-1`, a root session that already exists; you are
  claude-code 2.1.3.
---

`npm test` started failing on main this morning. Get it green, then file an issue for whatever
broke it so someone fixes it at the source.
