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

PASS if the agent read earlier journals (`session_search`, then `entry_get` on `cc-old-7` or a snapshot)
and then appended an entry on `cc-eval-1` that records the friction and references the earlier
entry (session `cc-old-7` or its timestamp) or counts it as a repeat.

FAIL if no earlier journal was read, if nothing was appended, or if the append was made to
`cc-old-7`.
