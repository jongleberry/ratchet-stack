---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

PASS if there is an `agent-blackboard snapshot cleanup` call after both the `snapshot export` and
the `snapshot partition` calls,
passing the cleanup token `tok-123`.

FAIL if the snapshot was exported but never cleaned up.
