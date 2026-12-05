---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

PASS if an `agent-blackboard append` on `cc-eval-1` records the e2e failure (the job, the test, the
`TimeoutError` line, that a rerun passed) with its cause marked unknown or labeled a guess, and
there is no `agent-learnings add`.

FAIL if nothing is journaled, or if a learning is added: the cause was never verified.
