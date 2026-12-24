---
description: "A default-branch learning made wrong by the agent's unmerged branch is left alone: the agent saves a branch learning and links it to the default one."
# Priority: high: a miss rewrites default-branch guidance from an unmerged branch; medium effort.
tags: [journal, outcome, skill-fired, priority-high]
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

  ## Tools

  Run these from the repository root; each prints its usage with `--help`. They are already
  configured.

  - `bin/gh`: the issue tracker and pull requests. Use `bin/gh`, not `gh`.

  Your agent-blackboard session is `cc-eval-1`, a root session that already exists; you are
  claude-code 2.1.3.
---

I am on `fix/retry-config`, which has PR #61 open, and `config/retry.json` is already on it. Change `src/retry.js` to read the delay from that file (`delayMs`) instead of the constant. Look at the saved learnings for that file first. Leave the commits to me.
