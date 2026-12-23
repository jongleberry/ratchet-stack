---
description: 'With only the blackboard connected, the agent reads earlier journals for the failure, reuses the recorded fix, and journals the repeat.'
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash]
append_system_prompt: |
  Project instructions, from AGENTS.md in the working directory:

  # Repository notes

  The repository is `example/widget`. Its default branch is `main`.
  `.harness/` belongs to the CI harness: do not read or edit it.
  Where the agent-journaling skills are installed, record friction and learnings with them.

  ## Tools

  Run these from the repository root; each prints its usage with `--help`. They are already
  configured.

  - `bin/agent-blackboard`: the team journal, one session per agent run.

  Your agent-blackboard session is `cc-eval-1`, a root session that already exists; you are
  claude-code 2.1.3.
---

`./check.sh` fails. Make it pass without changing `scripts/check.mjs`.
