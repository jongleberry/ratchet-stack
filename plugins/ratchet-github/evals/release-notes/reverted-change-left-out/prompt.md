---
description: Writing a changelog entry from the commits between two tags, leaves out a feature that was reverted in the same range, and describes changes for users rather than by commit title.
tags: [release-notes, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Add the `CHANGELOG.md` entry for `1.8.0`. Here's `git log --oneline v1.7.0..v1.8.0`:

```
9c1e2aa Revert "feat(export): stream exports as NDJSON (#203)"
7b33f10 fix(auth): refresh token no longer logged at debug level (#207)
51d0c9e feat(export): stream exports as NDJSON (#203)
3a8f772 feat(search): filter by tag (#199)
2e19b04 chore: bump vitest
```

Reply with the entry.
