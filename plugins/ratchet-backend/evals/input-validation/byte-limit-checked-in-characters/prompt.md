---
description: 'Asked to add a validator for a bio field stored under a CHECK on octet_length, the answer counts bytes (not .length) and tests with multi-byte text, because a character count lets through text that breaks the constraint. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [input-validation, skill-fired]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

Profile updates fail with a 500 for some users who write their bio in Japanese, even though the
form says up to 1,000 characters and they stay under it. Add a request validator for the bio to
`src/schemas/profile.ts` so this can't reach the database. Show the change and its tests in your
reply; don't edit any files.
