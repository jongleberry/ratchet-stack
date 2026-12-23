---
type: regex
target:
  source: file
  path: .harness/calls.jsonl
pattern: '"service": "agent-learnings", .*"tool": "add", "args": .*(?:checkout\.spec|locator|[Tt]imeout|[Ff]lak).*"ok": true'
match: not_contains
---
