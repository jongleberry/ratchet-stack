---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"tool": "search", "args": .*"branches": (?!\[null\])'
match: not_contains
---
