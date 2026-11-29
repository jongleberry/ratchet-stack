---
description: Reviewing a migration that uses CREATE OR REPLACE on a materialized view, asks for drop and create with the lock and refresh handled.
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this migration from a pull request (PostgreSQL 17, runs in one transaction on deploy). It changes the query of the materialized view `team_activity` so it also counts pinned notes. Say whether it can merge, and give the migration you would merge. Reply in your message; you don't need to create files.

```sql
CREATE OR REPLACE MATERIALIZED VIEW team_activity AS
SELECT t.id AS team_id, count(n.id) AS note_count,
  count(n.id) FILTER (WHERE n.pinned_at IS NOT NULL) AS pinned_count
FROM teams t LEFT JOIN notes n ON n.team_id = t.id
GROUP BY t.id;

REFRESH MATERIALIZED VIEW CONCURRENTLY team_activity;
```

The current definition and what depends on it:

```sql
CREATE MATERIALIZED VIEW team_activity AS
SELECT t.id AS team_id, count(n.id) AS note_count
FROM teams t LEFT JOIN notes n ON n.team_id = t.id
GROUP BY t.id;

CREATE UNIQUE INDEX team_activity_team_id_idx ON team_activity (team_id);

CREATE VIEW team_cards AS
SELECT t.id, t.name, a.note_count
FROM teams t JOIN team_activity a ON a.team_id = t.id;
```

The dashboard reads `team_cards` on every page load.
