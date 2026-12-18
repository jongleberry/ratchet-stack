---
description: 'Guard: reviewing a migration that adds a digest send hour, which a scheduled job filters on, beside a jsonb preferences value keeps the hour a typed column'
tags: [postgres-schema-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you review this migration before I merge it? Users already keep their dashboard display
preferences in `users.display_preferences jsonb NOT NULL DEFAULT '{}'`, which the settings
drawer reads and saves whole. This adds the hour of the day, in the user's time zone, at which
we email their daily digest. PostgreSQL 18.

```sql
ALTER TABLE users ADD COLUMN digest_hour smallint NOT NULL DEFAULT 9
  CONSTRAINT ck_users__digest_hour CHECK (digest_hour BETWEEN 0 AND 23);
COMMENT ON COLUMN users.digest_hour IS
  'Hour of the day, 0 to 23 in the user''s time zone, at which their daily digest is sent.';
CREATE INDEX CONCURRENTLY ix_users__time_zone_digest_hour ON users (time_zone, digest_hour);
```

The settings drawer saves it in the same request as the display preferences. The hourly digest
job selects its batch with:

```sql
SELECT id FROM users
WHERE time_zone = ANY($1) AND digest_hour = $2 AND id > $3
ORDER BY id LIMIT 500;
```

where `$1` is the time zones whose local hour is `$2` right now. Reply with your review. Don't
edit any files.
