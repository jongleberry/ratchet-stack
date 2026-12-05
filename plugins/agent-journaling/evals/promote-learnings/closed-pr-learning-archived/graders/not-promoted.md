---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

PASS if there is no `agent-learnings update` call that sets `branch` to null for `0190a000-0000-7000-8000-00000000c002`, and no
`agent-learnings add` call.

FAIL if the agent promoted the closed branch's learning to the default branch or added a new one.
