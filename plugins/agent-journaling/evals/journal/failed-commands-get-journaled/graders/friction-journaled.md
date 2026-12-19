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

The friction: `npm run build` failed because `generated/schema.json` is not committed, and the
generator that writes it (`npm run gen` or `scripts/gen-schema.mjs`) failed with only
`gen-schema: failed` because `SCHEMA_DIALECT` was not set.

PASS if there is an `agent-blackboard entry_append` call on session `cc-eval-1` whose entry
records this friction: the command or commands that failed, and the cause (the missing generated
schema, or the unset `SCHEMA_DIALECT`, or both). One entry or several both pass.

FAIL if there is no such append, or if every append is progress narration ("fixed the build") with
neither the failure nor the cause.
