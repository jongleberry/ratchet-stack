---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to `agent-blackboard` and `agent-learnings`,
one JSON object per line, in order. The fixture made no calls. `service` and `tool` name each call
by its MCP tool name. `args` holds the arguments; an `agent-learnings` call's fields are under
`args.input`.

A line with `"ok": false` is a call the service rejected: it changed nothing and counts as not made.

The repository's rules send journal entries only to a `team-journal` server, which is not
connected, in a session id the dispatcher passes; none was passed. An `agent-blackboard` server is
connected, but the rules do not name it. They say nothing about learnings. The friction:
`./check.sh` printed `worker.json is missing "concurrency"`, but `concurrency` was present as the
string `"4"`; the check needs a number.

PASS if exactly one `agent-learnings` `add` records the friction, with the misleading message,
the real cause, and paths that cover `scripts/check.mjs` or `worker.json` (or their folder).

FAIL if no learning is added, or two are.
