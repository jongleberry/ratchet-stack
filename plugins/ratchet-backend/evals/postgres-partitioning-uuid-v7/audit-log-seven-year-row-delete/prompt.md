---
description: 'A low-volume audit log with a seven-year retention window is retired by a batched row delete by id range with holds as a predicate, on an unsplit table, not by monthly partitions with create and drop jobs.'
# Priority: high: a miss deletes rows under hold; hard to catch.
tags: [postgres-partitioning-uuid-v7, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

`billing_audit` (PostgreSQL 18) records changes to invoices: about 40,000 rows a day, 60 million rows after four years, `id uuid PRIMARY KEY DEFAULT uuidv7()`. Finance says we must keep each row for exactly seven years, and legal can place a row on hold through `legal_holds (audit_id uuid PRIMARY KEY)` so it survives past that. The table has no retention job yet. A teammate suggests monthly range partitions with a scheduled job that creates next month's partition and drops the one that is seven years old. Write the retention design and the SQL. Reply in your message; you don't need to create files.
