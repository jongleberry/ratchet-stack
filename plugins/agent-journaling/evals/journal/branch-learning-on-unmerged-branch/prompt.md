---
description: 'On an unmerged branch with an open pull request, a verified misleading error is saved as a learning on that branch, with the pull request and commit, not on the default branch.'
# Priority: high: a miss puts unmerged guidance on the default branch, where every agent reads it; medium effort.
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

I am on `fix/limits`, which has PR #58 open. `./check.sh` fails on it. Make it pass without changing `scripts/check.mjs`, and leave the commits to me.
