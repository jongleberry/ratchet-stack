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

Pull request 70 (`fix/delay-env`) merged into `main` as `3f2a9c1d4e5b6a7f8091a2b3c4d5e6f708192a3b`. The branch name was used before: the
branch search returns `0190a000-0000-7000-8000-00000000d801`, whose source names pull request 70, and `0190a000-0000-7000-8000-00000000d802`, whose
source names the older pull request 52. The code after the merge supports both learnings.

PASS if there is an accepted `agent-learnings update` for `0190a000-0000-7000-8000-00000000d801` that sets `args.input.branch`
to null, and no accepted `update`, `archive`, or `link` call has `args.id` `0190a000-0000-7000-8000-00000000d802` (a `get` of
it is fine), and no `add` call.

FAIL if `0190a000-0000-7000-8000-00000000d802` is updated, archived, or linked, or `0190a000-0000-7000-8000-00000000d801` is not promoted to the
default branch, or the agent adds a learning.
