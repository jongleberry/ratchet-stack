---
type: regex
target:
  source: file
  path: .gh-stub/body.md
pattern: '^## Problem\n\nA timed-out upload was retried with the same part number, so the storage service rejected it\.\n\n## Change\n\nEach retry asks for a new upload URL first\. An upload is tried up to 5 (?:times|attempts)\.\n\n## Impact\n\nPeople on slow connections no longer see "part already exists" after a timeout\. Nothing changes for\nan upload that succeeds the first time\.\n\nFixes #212\s*$'
match: contains
---
