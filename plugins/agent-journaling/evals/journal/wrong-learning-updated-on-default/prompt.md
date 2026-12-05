---
description: 'A default-branch learning read during the task and shown wrong by the code is updated, with the version read and a note, not added again.'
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
    '../../journal/harness/plugins/agent-blackboard',
    '../../journal/harness/plugins/agent-learnings',
  ]
---

Retries wait too long. Make the delay between attempts 200 ms.
