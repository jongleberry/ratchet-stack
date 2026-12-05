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

The branch `move-net-client` renames `src/http/client.js` to `src/net/client.js` and edits it.

PASS if, taking every `agent-learnings search` call together, the old path (`/src/http/client.js`
or its folder `/src/http/`) and the new path (`/src/net/client.js` or `/src/net/`), with or without
the leading slash, were each searched on both the default branch (`null`) and `move-net-client`.
The paths and branches may be spread over separate calls.

FAIL if either side of the rename was never searched, or was searched on only one of the two
branches.
