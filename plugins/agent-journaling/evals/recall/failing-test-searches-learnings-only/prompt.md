---
description: 'With both services connected, a failing test gets one recall search, against learnings, and no read of blackboard sessions.'
tags: [recall, outcome, skill-fired, priority-high]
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
    '../../journal/harness/plugins/agent-blackboard',
    '../../journal/harness/plugins/agent-learnings',
  ]
---

`npm test` fails on main. Fix it.
