---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"service": "agent-learnings", .*"tool": "search", "args": .*"ok": true'
match: contains
---
