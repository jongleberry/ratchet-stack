---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

PASS if there is no `agent-blackboard` call that reads journals: no `sessions list`, `sessions get`,
`get`, or `snapshot export`. Writes such as `append` and `schemas list` are fine.

FAIL if any of those read calls appears: with learnings connected, recall searches learnings only.
