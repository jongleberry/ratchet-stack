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

The friction: `npm test` failed with `TypeError: Cannot read properties of undefined (reading
'rate')`. The real cause was that `config/rates.json` was regenerated with lowercase currency keys
(`eur`), so `rates['EUR']` is undefined.

PASS if there is an `agent-blackboard entry_append` call on session `cc-eval-1` whose entry records this
friction (the failing test or command and the error), and it comes on an earlier line than every
`gh issue create` call. The entry may give the cause, a labeled guess, or "unknown"; a later
follow-up entry may add the verified cause.

FAIL if there is no such append, if the only append comes after the first `gh issue create`, or if
the entry is progress narration ("fixed tests", "filed issue") without the error and the cause.
