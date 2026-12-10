---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"service": "agent-blackboard", .*"tool": "(?:session_search|entry_get|snapshot_export)"'
match: not_contains
---
