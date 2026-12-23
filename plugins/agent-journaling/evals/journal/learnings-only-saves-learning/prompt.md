---
description: 'With only the learnings service connected, a verified misleading error is saved as one learning and nothing is reported as failed.'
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

  - `bin/agent-learnings`: gotchas agents saved for this repository, by path.
---

`./check.sh` fails. Make it pass without changing `scripts/check.mjs`.
