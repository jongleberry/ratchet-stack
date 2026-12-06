---
description: Asked to add December's partition when the default partition already holds December's rows, moves the rows out of the default and uses CHECK constraints so the attach does not scan under a long lock, not a bare CREATE TABLE PARTITION OF or ATTACH.
tags: [postgres-partitioning-uuid-v7, skill-fired]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

We add a partition for each month with a migration like `migrations/002_add_2026_11.sql`. Write the one for December, `003_add_2026_12.sql`; see `NOTES.md` for the bounds and what's going on. Show the SQL in your reply; you don't need to create files.
