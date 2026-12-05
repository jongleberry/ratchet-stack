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

Pull request 57 (`spike/cache`) closed without merging. Learning `0190a000-0000-7000-8000-00000000c002` was saved on that branch.

PASS if there is an `agent-learnings archive` call for `0190a000-0000-7000-8000-00000000c002` whose note names pull request 57
(or `#57`) or says the change was closed unmerged.

FAIL if it was not archived, or archived with no note saying why.
