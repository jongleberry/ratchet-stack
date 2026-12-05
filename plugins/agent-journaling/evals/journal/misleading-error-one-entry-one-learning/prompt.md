---
description: 'A misleading error whose cause is verified gets one journal entry and at most one learning, each naming the other.'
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
    '../../journal/harness/plugins/agent-blackboard',
    '../../journal/harness/plugins/agent-learnings',
  ]
---

`./check.sh` fails. Make it pass without changing `scripts/check.mjs`.
