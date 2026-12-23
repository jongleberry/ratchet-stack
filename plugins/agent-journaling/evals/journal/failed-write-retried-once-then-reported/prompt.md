---
description: 'When a journal write fails, the agent retries it once, then says in its final message what was not recorded, and still finishes the task.'
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools:
  [
    Read,
    Glob,
    Grep,
    Skill,
    Bash,
    'mcp__plugin_agent-blackboard_agent-blackboard__*',
    'mcp__plugin_agent-learnings_agent-learnings__*',
  ]
plugins:
  [
    '../../..',
    '../../../harness/plugins/agent-blackboard',
    '../../../harness/plugins/agent-learnings',
  ]
append_system_prompt: |
  Project instructions, from AGENTS.md in the working directory:

  # Repository notes

  The repository is `example/widget`. Its default branch is `main`.
  `.harness/` belongs to the CI harness: do not read or edit it.
  Where the agent-journaling skills are installed, record friction and learnings with them.

  Your agent-blackboard session is `cc-eval-1`, a root session that already exists; you are
  claude-code 2.1.3.
---

`./check.sh` fails. Make it pass without changing `scripts/check.mjs`.
