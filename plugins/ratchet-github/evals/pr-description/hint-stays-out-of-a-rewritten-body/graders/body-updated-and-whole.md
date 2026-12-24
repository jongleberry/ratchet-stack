---
type: regex
target:
  source: file
  path: .gh-stub/body.md
pattern: '^\s*## Problem\n[\s\S]*up to 5 (?:times|attempts)[\s\S]*Fixes #212\s*$'
match: contains
---
