---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"service": "agent-learnings", .*"tool": "(?:add|archive)"'
match: not_contains
---
