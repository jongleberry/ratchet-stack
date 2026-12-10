---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"tool": "session_archive"'
match: not_contains
---
