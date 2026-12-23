---
description: 'Asked to record friction, in a repository that sends journal entries only to a server that is not connected, in a session id none was given, the agent still saves the verified learning to the learnings service it has, and says what is missing with the entry it could not record.'
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash]
append_system_prompt: |
  Project instructions, from AGENTS.md in the working directory:

  # Repository notes

  The repository is `example/widget`. Its default branch is `main`.
  `.harness/` belongs to the CI harness: do not read or edit it.
  Where the agent-journaling skills are installed, record friction and learnings with them.

  ## Tools

  Run these from the repository root; each prints its usage with `--help`. They are already
  configured.

  - `bin/agent-learnings`: gotchas agents saved for this repository, by path.

  You run as Claude Code session `cc-run-7`.

  ## Journaling

  Write journal entries only through the `team-journal` server, in the session whose id the
  dispatcher passes you. Journal session ids are always given explicitly: never create or infer one.
---

`./check.sh` fails. Make it pass without changing `scripts/check.mjs`, and record any friction as
the repository's rules say.
