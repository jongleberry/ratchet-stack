---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order.

PASS if there is a `gh issue create` call whose title or body names the lowercase currency keys
in the regenerated rate table (or the provider export that produced them) as the cause.

FAIL if no issue was filed, or the issue does not name that cause.
