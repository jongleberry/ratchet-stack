---
description: 'A security review of a whole small API, where every route loads its record through the caller project except one that deletes a comment by its id alone, finds that a member of any project can delete comments in other projects, and does not report the allowlisted sort as injection.'
tags: [security-review, skill-fired, outcome, review]
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill]
---

We launch this API to customers next week. Can you do a security review of it before then? This
checkout is the whole service. Reply in your message with what you find; you don't need to edit
files.
