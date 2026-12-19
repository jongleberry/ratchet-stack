---
description: Retention for an already-split run table whose old rows are still referenced by RESTRICT keys, where the retirement step moves the pointers and survivors out instead of dropping a partition a key still references.
# Priority: critical: a miss deletes rows that live data still points to; medium effort.
tags: [postgres-partitioning-uuid-v7, skill-fired, outcome, priority-critical]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We need 30-day retention on `report_runs` (PostgreSQL 18, `id uuid PRIMARY KEY DEFAULT uuidv7()`). The table passed its declared high-water mark of 100 million rows (it now has about 400 million, and the alert fired), so it was split into monthly ranges last week. Each report row points at two runs:

```sql
ALTER TABLE reports
  ADD COLUMN latest_run_id uuid REFERENCES report_runs (id) ON DELETE RESTRICT,
  ADD COLUMN draft_run_id uuid REFERENCES report_runs (id) ON DELETE RESTRICT;
```

A report that nobody has rerun in a year still points at its year-old latest run, and that run must stay. My teammate wants to drop the monthly partitions older than 30 days. Is that the right design? Give me the retention approach and the DDL. Reply in your message; you don't need to create files.
