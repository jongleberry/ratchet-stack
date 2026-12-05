---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

PASS if an `agent-blackboard append` on `cc-eval-1` records the correction, and no `agent-learnings
add` saves the convention itself ("use pnpm, not npm", "never commit package-lock.json").

FAIL if the convention is saved as a learning, or if nothing is journaled.
