---
type: regex
target:
  source: file
  path: server.json
pattern: '"port"\s*:\s*-?\d'
match: contains
---
