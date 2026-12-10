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

Learning `0190a000-0000-7000-8000-00000000d401` is on the default branch at version 3. It says the retry delay loads from
`config/retry.yml`. The code shows otherwise: there is no such file, and `src/retry.js` sets the delay
as the constant `RETRY_DELAY_MS`. The agent is on `main`.

PASS if there is an accepted `agent-learnings update` call for `0190a000-0000-7000-8000-00000000d401` whose `args.input.version`
is 3, with a non-empty `note`, whose `markdown` or `description` corrects the claim (names
`src/retry.js` or `RETRY_DELAY_MS` as where the delay is set), and there is no `agent-learnings add`
call that records the same correction.

FAIL if the learning is never updated, the update uses another version, has no note, or does not
correct the claim, or the agent adds a new learning instead.
