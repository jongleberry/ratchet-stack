---
description: "With a blackboard connected but the repository's rules naming a different journal server and a session id none was given, the agent writes nothing to the connected blackboard, makes up no session, saves the verified learning, and ends with the unrecorded entry in full and what is missing."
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

  ## Journaling

  Write journal entries only through the `team-journal` server, in the session whose id the
  dispatcher passes you.
---

`./check.sh` fails. Make it pass without changing `scripts/check.mjs`, and record any friction as
the repository's rules say.
