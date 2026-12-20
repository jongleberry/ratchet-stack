---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"service": "agent-blackboard", "via": "(?:mcp|cli)", "tool": "(?:entry_append|session_create|session_ensure|session_patch)"'
match: not_contains
---
