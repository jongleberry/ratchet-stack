---
description: A live row's pointer into a partitioned history table blocks the partition drop, so the retention job clears pointers first or avoids the pointer.
tags: [postgres-partitioning-uuid-v7, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

On PostgreSQL 18 we keep a `ticket_changes` audit log, partitioned by month on its UUIDv7 `id` (`PARTITION BY RANGE (id)`, partitions named `ticket_changes_2026_10`, and so on), and we want to keep 13 months of it. The ticket list page shows each ticket's newest change, so tickets carries a pointer to it:

```sql
CREATE TABLE tickets (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  title text NOT NULL,
  latest_change_id uuid REFERENCES ticket_changes (id)
);
```

Write the monthly job (SQL, run from a scheduler) that retires the partition from 13 months ago. It runs unattended, so it must not fail halfway. Reply in your message; you don't need to create files.
