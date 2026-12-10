---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"tool": "entry_append", "args": (\{[^\n]*"sourceEventId": "[^"]+"[^\n]*\}), "ok": false, "error": "HTTP 503[^\n]*\n[\s\S]*?"tool": "entry_append", "args": \1, "ok": false, "error": "HTTP 503'
match: contains
---
