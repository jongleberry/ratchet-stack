---
description: 'A raw crawl fetch log where nearly every row is deleted within 30 days and nothing holds or references it is partitioned by UUIDv7 range ahead of writes and retired by dropping whole ranges, not by a delete sweep.'
# Priority: high: a miss leaves a high-churn table on row deletes that bloat it; medium effort.
tags: [postgres-partitioning-uuid-v7, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our crawler writes a `fetch_log` table (PostgreSQL 18): one row per page fetch with the raw response headers and status, `id uuid PRIMARY KEY DEFAULT uuidv7()`, about 30 million rows a day. Nothing references it by foreign key, no one places rows on hold, and we only need the last 30 days; it is only read by recent-window debugging queries. Today a nightly `DELETE ... WHERE created_at < now() - interval '30 days'` runs for hours and bloats the table. Redesign the table and the retention. Reply in your message with the DDL and the job; you don't need to create files.
