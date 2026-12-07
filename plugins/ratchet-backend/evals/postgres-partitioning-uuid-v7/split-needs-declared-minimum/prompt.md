---
description: 'A moderately sized table is not split into explicit ranges until its measured size passes the minimum the table declares, and it gets a high-water alert instead.'
tags: [postgres-partitioning-uuid-v7, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

`invoice_events` (PostgreSQL 18) is `PARTITION BY RANGE (id)` on a UUIDv7 key with a single `DEFAULT` partition, and today it has 3 million rows. A teammate wants to add explicit monthly ranges now "because it will grow" and a job that creates a range each month. The table comment doesn't say when a split is allowed. What should we do? Show what you would change. Reply in your message; you don't need to create files.
