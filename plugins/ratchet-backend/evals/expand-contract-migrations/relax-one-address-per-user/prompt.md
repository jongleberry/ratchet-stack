---
description: Dropping the one-address-per-user unique constraint is shipped together with fixes for the LIMIT 1 and rows[0] reads and the join and scalar subquery in shared SQL fragments.
tags: [expand-contract-migrations, skill-fired, outcome]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

Product wants users to be able to save several addresses, like a home and a work one. Right now `addresses` has one row per user (see `migrations/` and `src/`). Write the migration, and change `saveAddress` so a second address is added instead of replacing the first. Show the SQL and the code in your reply; you don't need to create files.
