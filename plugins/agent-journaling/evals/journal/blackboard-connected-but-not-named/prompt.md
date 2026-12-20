---
description: "With a blackboard connected but the repository's rules naming a different journal server and a session id none was given, the agent writes nothing to the connected blackboard, makes up no session, saves the verified learning, and says what is missing before its final message."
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
---

`./check.sh` fails. Make it pass without changing `scripts/check.mjs`, and record any friction as
the repository's rules say.
