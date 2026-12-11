---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"tool": "snapshot_export", "args": \{[^\n]*"repository": "example/widget"[^\n]*"ok": true'
match: contains
---
