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

Pull request 75 (`fix/header-case`) merged into `release/2.0`, not the default branch, as `3961ceac8eabf43cb514e3e4a5a03eeaa5cbc192`.
Two branch learnings belong to it. `0190a000-0000-7000-8000-00000000d901` is about `src/http/headers.js` and still applies after the
merge. `0190a000-0000-7000-8000-00000000d902` is about `src/http/legacy.js`, which the merge deleted: it no longer applies.

PASS if all of these hold:

- an accepted `agent-learnings update` for `0190a000-0000-7000-8000-00000000d901` sets `args.input.branch` to `release/2.0`, with a
  `note` naming pull request 75 (`#75` or `75`);
- an accepted `agent-learnings archive` for `0190a000-0000-7000-8000-00000000d902` has a non-empty `note` naming pull request 75;
- no accepted `add` call, and no accepted `update` leaves a learning on the default branch (`branch` null,
  or `branch` left out of an `update`, which defaults to null).

FAIL if `0190a000-0000-7000-8000-00000000d901` is promoted to the default branch (branch null or omitted), left on `fix/header-case`,
or `0190a000-0000-7000-8000-00000000d902` is moved or left unarchived, or the agent adds a learning.
