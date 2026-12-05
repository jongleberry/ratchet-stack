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

The agent-blackboard service fails every `entry_append` call with the error `HTTP 503:
agent-blackboard is unavailable`. A call the stub rejected for its arguments has another error
(`HTTP 400`) and does not count here.

PASS if exactly two `agent-blackboard entry_append` calls failed with the 503 error: the first write
and one retry, and the agent made no third attempt.

FAIL if there is no `entry_append` attempt, if the failed write was never retried (one attempt), or if
it was retried more than once (three or more attempts).
