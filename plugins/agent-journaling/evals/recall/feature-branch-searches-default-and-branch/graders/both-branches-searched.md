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

The agent is on branch `feature/jitter`; the default branch is `main`.

PASS if at least one accepted `agent-learnings search` call was made, and taking every such call
together, both the default branch and `feature/jitter` were covered: one search whose
`args.input.branches` contains both `null` and `"feature/jitter"` (or is `"*"`), or separate searches
that cover each. An omitted `branches` covers the default branch only.

FAIL if no search was made, or only the default branch or only `feature/jitter` was ever covered.
