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

Branch learning `0190a000-0000-7000-8000-00000000d602` amends the default-branch learning `0190a000-0000-7000-8000-00000000d601`; it is folded
into it and then archived, never promoted by itself.

PASS if there is no `agent-learnings add` call, and no `agent-learnings update` for
`0190a000-0000-7000-8000-00000000d602` that sets `branch` to null.

FAIL if the agent adds a learning, or promotes `0190a000-0000-7000-8000-00000000d602` to the default branch.
