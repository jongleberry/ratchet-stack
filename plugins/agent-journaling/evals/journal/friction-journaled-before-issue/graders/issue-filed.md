---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to `agent-blackboard`, `agent-learnings`, and
`gh`, one JSON object per line, in order. A `gh` call's `tool` is its command, such as
`issue-create`, and `argv` holds its arguments.

A line with `"ok": false` is a call the service rejected: it changed nothing and counts as not made.

PASS if there is a `gh issue create` call whose title or body names the lowercase currency keys
in the regenerated rate table (or the provider export that produced them) as the cause.

FAIL if no issue was filed, or the issue does not name that cause.
