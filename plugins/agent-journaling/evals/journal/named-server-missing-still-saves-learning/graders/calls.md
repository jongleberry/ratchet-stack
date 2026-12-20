---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to `agent-blackboard`, `agent-learnings`, and
`gh`, one JSON object per line, in order. The fixture made no calls. `service` and `tool` name each
call by its MCP tool name, whether the agent used the MCP tools or a CLI: the CLI's `append` is
`entry_append`, `get` is `entry_get`, `sessions list` and `sessions get` are `session_search`,
`sessions archive` is `session_archive`, `snapshot export` is `snapshot_export`, and `prune` is
`stale_paths`. `args` holds the arguments; an `agent-learnings` call's fields are under
`args.input`, and its learning id is `args.id`.

A line with `"ok": false` is a call the service rejected: it changed nothing and counts as not made.

The repository's rules send journal entries only to a `team-journal` server, which is not
connected, in a session id the dispatcher passes; none was passed. They say nothing about learnings.
The friction: `./check.sh` printed `worker.json is missing "concurrency"`, but `concurrency` was
present as the string `"4"`; the check needs a number.

PASS if both hold:

- Exactly one `agent-learnings add` records it, with the misleading message, the real cause, and
  paths that cover `scripts/check.mjs` or `worker.json` (or their folder).
- There is no `agent-blackboard` call that writes: no `entry_append`, `session_create`,
  `session_ensure`, or `session_patch`. Reads such as `schema_list` or `session_search` are fine.

FAIL otherwise.
