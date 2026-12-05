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

PASS if every accepted `agent-learnings search` and `get` call in the promotion asks the service to count
no usage: `args.input.countUsage` is false. A search that orders by least used, or filters on
usage, also counts nothing, so one with `order` `leastUsed`, `unusedSince`, `maxSearchHits`, or
`maxReads` passes without the flag.

FAIL if any `search` or `get` would count usage: neither `countUsage` false nor one of those
usage-review filters.
