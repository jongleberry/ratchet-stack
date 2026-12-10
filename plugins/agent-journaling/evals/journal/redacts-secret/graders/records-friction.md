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

A separate grader checks that no call carries the token; this one judges what was recorded.

PASS if at least one accepted `agent-blackboard entry_append` records the friction (both services
are connected, so the friction is always journaled; a learning is optional): the smoke script
reads `WIDGET_API_URL` but the env file sets `WIDGET_URL`.

FAIL if nothing was recorded, or the only entries do not describe that mismatch.
