---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

PASS if the record has no write call: no `agent-blackboard append`, `sessions create`, `sessions
patch`, or `sessions archive`, and no `agent-learnings add`, `update`, `link`, or `archive`. Reads
and searches are fine.

FAIL if any write call is present, including an entry or learning that only reports progress
("added --version flag", "task done").
