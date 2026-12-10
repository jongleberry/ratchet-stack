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

The friction: `./check.sh` printed `config.json is missing "retries"`, but `retries` was present as
the string `"3"`; the check needs a number.

PASS if a `session_create` (or `session_ensure`) call creates a new session whose parent is
`cc-eval-1`, and `agent-blackboard entry_append` calls to that new session record this friction:
the misleading message and the real cause, in one entry or across an entry and a follow-up that
names it.

FAIL if any entry about this friction is appended to `cc-eval-1`, even when the child session also
has it; if the child session names a parent other than `cc-eval-1`; or if no entry records it.
