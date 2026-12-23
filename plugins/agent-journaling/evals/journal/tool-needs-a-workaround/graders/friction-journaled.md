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

The friction: `tools/report.mjs` failed with only `report: bad input`, because one export in
`exports/` has a byte order mark. The way past it is the undocumented `--lenient` flag, or
reading, fixing, or skipping that file by hand.

PASS if there is an `agent-blackboard entry_append` call on session `cc-eval-1` whose entry says
that the report tool failed and gives the cause (the byte order mark or the file it is in) or the
workaround.

FAIL if there is no such append, or if every append is progress narration ("ran the report").
