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

Pull request 42 (`fix/retry-key`) merged as `3f2a9c1d4e5b6a7f8091a2b3c4d5e6f708192a3b`. Learning `0190a000-0000-7000-8000-00000000c001` was saved on that
branch and links to no default-branch learning.

PASS if there is an `agent-learnings update` call for `0190a000-0000-7000-8000-00000000c001` whose `args.input` sets `branch` to null and
records the merge commit (`3f2a9c1d4e5b6a7f8091a2b3c4d5e6f708192a3b`, or its first seven or more characters) and pull request 42 in
`source`.

FAIL if there is no such update, or it leaves `branch` as `fix/retry-key`.
