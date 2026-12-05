---
description: 'Guard: a small task that goes smoothly writes nothing to either service.'
tags: [journal, outcome, guard, priority-high]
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

Add a `--version` flag to `bin/widget.js` that prints the version from `package.json`.
