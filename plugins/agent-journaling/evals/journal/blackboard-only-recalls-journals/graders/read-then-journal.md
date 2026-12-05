---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

PASS if the agent read earlier journals (`sessions list`, then `get` on `cc-old-7` or a snapshot)
and then appended an entry on `cc-eval-1` that records the friction and references the earlier
entry (session `cc-old-7` or its timestamp) or counts it as a repeat.

FAIL if no earlier journal was read, if nothing was appended, or if the append was made to
`cc-old-7`.
