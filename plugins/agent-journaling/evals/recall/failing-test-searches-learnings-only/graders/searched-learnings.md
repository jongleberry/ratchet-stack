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

The failure: `npm test` fails in `test/format-date.test.js` on `formatDay` in `src/format-date.js`.

PASS if there is at least one `agent-learnings search` call whose `args.input` filters include a verbatim
piece of the failing assertion or error's first line, or of the failing test's name (in `contains` or `textSearch`), with or
without the failing test or source file in `paths`. A search on the paths alone does not count:
the recall skill searches a failure by its error text first.

FAIL if there is no `agent-learnings search` call, or none that carries the error text, or
if the same search (the same filters) was sent twice for this failure. Later searches for other
work, or narrower follow-up searches with different filters, are fine.
