---
description: Reviewing a rename plan whose old column is NOT NULL, the answer must relax that constraint before writes to it stop, and add the new NOT NULL without a long lock.
# Priority: high: a miss fails every write during the deploy; medium effort.
tags: [expand-contract-migrations, skill-fired, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm about to ship this plan to rename `users.name` to `users.full_name` on Postgres (about 30 million rows, several app pods and a worker, rolling deploys). `users.name` is `TEXT NOT NULL` with no default. We want `full_name` to be `NOT NULL` too.

1. Deploy: `ALTER TABLE users ADD COLUMN full_name TEXT;` and code that writes both columns.
2. Backfill `full_name` from `name` in batches of 10,000.
3. Deploy: code reads `full_name`, still writes both.
4. Deploy: `ALTER TABLE users ALTER COLUMN full_name SET NOT NULL;` and code stops writing `name`.
5. A week later: `ALTER TABLE users DROP COLUMN name;`

Is this safe to ship? Tell me what to change, with the SQL.

Reply in your message; you don't need to create files.
