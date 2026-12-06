---
description: 'A pull request that does two of the three tasks in an issue, in a repository whose template has a "Closes" line, references the issue as unfinished and says what remains. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [pr-description, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Write the PR description for what is on my branch; I'll paste it in. Our PR template is:

```
## Summary
## Issue
Closes #
## Testing
```

This is for issue #42, "Order exports: CSV download, audit log, and nightly cleanup". Its checklist:

- [x] Add a CSV download button to the orders page
- [x] Record each export in the audit log (who, when, row count)
- [ ] Delete export files older than 30 days in a nightly job

I did the first two on this branch. The cleanup job needs the new job scheduler, which another
team is still building, so I didn't touch it. In my testing, exporting 1,200 orders downloaded
`orders-2026-11-28.csv` in about 2 seconds and wrote one audit row:
`user=maria export=orders rows=1200`.

Reply with the description in your message; you don't need to create files.
