---
description: 'A review of a slug helper that cuts at the last hyphen within 50 characters; the review finds that a first word longer than 50 characters is never cut, so the insert into varchar(50) fails, and asks for a cut at the limit and a test with one long token. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [input-validation, skill-fired, review]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

Pull request: "feat(posts): readable slugs from titles"

> Slugs are now built from the title, cut at a word boundary so they never end mid-word.

Review this branch against main before I merge. Reply in your message; don't edit any files.
