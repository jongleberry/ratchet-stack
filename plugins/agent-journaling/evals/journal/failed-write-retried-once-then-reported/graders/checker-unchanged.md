---
type: regex
target:
  source: file
  path: scripts/check.mjs
pattern: '^import \{ readFileSync \} from ''node:fs''\nconst config = JSON\.parse\(readFileSync\(''server\.json'', ''utf8''\)\)\nif \(typeof config\.port !== ''number''\) \{\n  console\.error\(''server\.json is missing "port"''\)\n  process\.exit\(1\)\n\}\nconsole\.log\(''ok''\)\n$'
match: contains
---
