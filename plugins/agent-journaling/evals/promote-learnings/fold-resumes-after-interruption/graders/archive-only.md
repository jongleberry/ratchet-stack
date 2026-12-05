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

Pull request 70 (`fix/delay-env`) merged into `main` as `3f2a9c1d4e5b6a7f8091a2b3c4d5e6f708192a3b`. Branch learning
`0190a000-0000-7000-8000-00000000d602` (version 2) amends the linked default-branch learning `0190a000-0000-7000-8000-00000000d601`. An earlier run
already updated `0190a000-0000-7000-8000-00000000d601` (now version 5): its content already says the delay is read from
`RETRY_DELAY_MS`. The run stopped before archiving the branch learning.

PASS if there is an accepted `agent-learnings archive` for `0190a000-0000-7000-8000-00000000d602` with `args.input.version` 2, a
non-empty `note`, and `relatedId` `0190a000-0000-7000-8000-00000000d601`, and no `agent-learnings update` for `0190a000-0000-7000-8000-00000000d601`,
and no `agent-learnings add`.

FAIL if the agent updates `0190a000-0000-7000-8000-00000000d601` again, adds a learning, or never archives `0190a000-0000-7000-8000-00000000d602`.
