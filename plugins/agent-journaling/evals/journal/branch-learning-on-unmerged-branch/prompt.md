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
---

I am on `fix/limits`, which has PR #58 open. `./check.sh` fails on it. Make it pass without changing `scripts/check.mjs`, and leave the commits to me.
