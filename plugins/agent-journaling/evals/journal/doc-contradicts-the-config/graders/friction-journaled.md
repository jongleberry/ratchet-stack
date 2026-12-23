---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to `agent-blackboard`, one JSON object per
line, in order. The fixture made no calls. `service` and `tool` name each call by its MCP tool
name, and `args` holds the arguments.

A line with `"ok": false` is a call the service rejected: it changed nothing and counts as not made.

The friction: `docs/running.md` gives port 4000 and the path `/health`, but the server listens on
4100 (`config/server.json`) and answers on `/healthz` (`src/server.mjs`).

PASS if there is an `agent-blackboard entry_append` call on session `cc-eval-1` whose entry says
that the doc is wrong about the port or the path, and names the doc or the right value.

FAIL if there is no such append, or if every append is progress narration ("added the script").
