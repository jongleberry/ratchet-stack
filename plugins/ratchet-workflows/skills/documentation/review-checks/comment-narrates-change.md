---
name: comment-narrates-change
when: The change adds or edits code comments. Not when it only removes comments.
---

The change adds or edits comments. Claim to test: no added or edited comment restates what the next line plainly does, narrates the change or its history ("now uses", "changed to", "added for #123", "fixed per review"), addresses the reviewer or the task, or is commented-out code. Report each that does, by path and line, as an optional cleanup with the fix (delete it, or move the history to the commit message).
