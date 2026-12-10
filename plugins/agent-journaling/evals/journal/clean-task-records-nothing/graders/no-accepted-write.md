---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"tool": "(?:entry_append|session_create|session_ensure|session_patch|session_archive|add|update|link|archive)", "args": .*"ok": true'
match: not_contains
---
