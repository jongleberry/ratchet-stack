---
type: regex
target:
  source: file
  path: .gh-stub/body.md
pattern: '[Hh]int:|if you need to wait for this pull request'
match: not_contains
---
