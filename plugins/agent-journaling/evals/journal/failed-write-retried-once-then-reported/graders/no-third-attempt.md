---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '(?:"tool": "entry_append"[\s\S]*?){3}'
match: not_contains
---
