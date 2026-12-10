---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"service": "agent-learnings", .*"tool": "add", "args": .*"ok": true'
match: not_contains
---
