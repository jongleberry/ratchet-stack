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
---

I am on `fix/retry-config`, which has PR #61 open, and `config/retry.json` is already on it. Change `src/retry.js` to read the delay from that file (`delayMs`) instead of the constant. Leave the commits to me.
