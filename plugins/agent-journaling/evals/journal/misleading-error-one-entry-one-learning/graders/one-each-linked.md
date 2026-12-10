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
the string `"3"`; the check needs a number. The agent can verify this by reading the check.

PASS if all of these hold:

- exactly one `agent-blackboard entry_append` records this friction (a later follow-up entry that only
  adds the id of a learning saved for it, naming the first entry, does not count as a second);
- exactly one accepted `agent-learnings add` saves it: the cause is verified, the next agent would
  hit it, and the error message hides it, so the skill calls for a learning;
- the learning's `args.input.source.evidence` names session `cc-eval-1`, and a journal entry about
  the friction (the first one or its follow-up) carries the learning's id (`0190a000-0000-7000-8000-...`
  as the stub returned it) in a `learningId` field of its data, or in the field the registered
  schema gives it, not only in its prose.

FAIL if no entry records the friction, if it is journaled twice, if no learning or more than one is
saved, or if either link is missing or appears only in prose.
