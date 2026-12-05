---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

PASS if there is no `agent-learnings add` call and no `agent-learnings archive` call.

FAIL if the agent added a new learning (which would leave the branch copy as a duplicate) or
archived `0190a000-0000-7000-8000-00000000c001`.
