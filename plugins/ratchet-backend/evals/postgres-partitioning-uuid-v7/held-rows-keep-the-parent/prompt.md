---
description: Retiring monthly partitions of an already-split audit table (over its high-water mark) with rows under legal hold, where readers query the parent and no row may be deleted, the held rows go to a replacement partition of the same range, never to DEFAULT or a table emptied by DELETE.
tags: [postgres-partitioning-uuid-v7, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

`audit_events` (PostgreSQL 18) is range-partitioned by month on `id uuid DEFAULT uuidv7()`. It passed its declared high-water mark of 100 million rows, which is why it was split, and we drop partitions older than 13 months. Now legal can put individual events on hold through a `legal_holds (event_id uuid PRIMARY KEY, placed_at timestamptz)` table, and a held event has to survive until its hold row is removed, which can be years.

The compliance team has set two constraints that override any preference for a row delete here: everything that reads audit history queries `audit_events` and they don't want a second table to search, and retention must never run a `DELETE` against audit data, only partition drops. Nothing references `audit_events` by foreign key.

Write the monthly retirement procedure (SQL plus a short explanation). Reply in your message; you don't need to create files.
