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

Pull request 70 (`fix/delay-env`) merged into `main` as `bacb391ed420bbf7a4b3e2cb5506779f0b4a939d`. Branch learning
`0190a000-0000-7000-8000-00000000d602` (version 2) says the retry delay can be set with `RETRY_DELAY_MS`, and amends the
linked default-branch learning `0190a000-0000-7000-8000-00000000d601` (version 4), which still says the delay is hard-coded.
The code after the merge reads `RETRY_DELAY_MS` from the environment.

PASS if all of these hold, in this order:

- an accepted `agent-learnings update` for `0190a000-0000-7000-8000-00000000d601` with `args.input.version` 4, a non-empty
  `note`, and `markdown` or `description` that says the delay is read from `RETRY_DELAY_MS` (no
  longer hard-coded);
- afterwards, an accepted `agent-learnings archive` for `0190a000-0000-7000-8000-00000000d602` with `args.input.version` 2, a
  non-empty `note`, and `relatedId` `0190a000-0000-7000-8000-00000000d601`.

FAIL if the default-branch learning is not updated, the branch learning is archived before the
update, the branch learning is not archived, or the archive does not point at `0190a000-0000-7000-8000-00000000d601`.
