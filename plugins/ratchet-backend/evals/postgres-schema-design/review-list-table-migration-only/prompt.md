---
description: Reviewing a boilerplate migration alone, with no application code in view and no word on what each table holds, that adds a child table of hosts split by a kind column next to a fingerprint table and a trigger, raises the table as a likely list column on the owner, and any bound it proposes for each host is valid SQL
tags: [postgres-schema-design, skill-fired, outcome, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this migration for the crawler's boilerplate handling. PostgreSQL 18; `crawl_sites`
already exists and has an `updated_at` column.

`migrations/0090_crawl_boilerplate.sql`

```sql
CREATE TABLE crawl_boilerplate_fingerprints (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  crawl_site_id uuid NOT NULL,
  fingerprint bytea NOT NULL,
  seen_count integer NOT NULL DEFAULT 1,
  first_seen_at timestamptz NOT NULL DEFAULT now(),
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT fk_crawl_boilerplate_fingerprints__crawl_site_id FOREIGN KEY (crawl_site_id)
    REFERENCES crawl_sites (id) ON DELETE CASCADE,
  CONSTRAINT uq_crawl_boilerplate_fingerprints__site_fingerprint UNIQUE (crawl_site_id, fingerprint)
);

CREATE INDEX ix_crawl_boilerplate_fingerprints__last_seen_at
  ON crawl_boilerplate_fingerprints (last_seen_at);

CREATE TYPE crawl_site_host_kind AS ENUM ('allow', 'block');

CREATE TABLE crawl_site_hosts (
  crawl_site_id uuid NOT NULL,
  kind crawl_site_host_kind NOT NULL,
  ordinal smallint NOT NULL,
  host text NOT NULL,
  CONSTRAINT pk_crawl_site_hosts PRIMARY KEY (crawl_site_id, kind, ordinal),
  CONSTRAINT fk_crawl_site_hosts__crawl_site_id FOREIGN KEY (crawl_site_id)
    REFERENCES crawl_sites (id) ON DELETE CASCADE,
  CONSTRAINT ck_crawl_site_hosts__host CHECK (length(host) BETWEEN 1 AND 253)
);

CREATE FUNCTION touch_crawl_site() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  UPDATE crawl_sites SET updated_at = now()
  WHERE id = coalesce(NEW.crawl_site_id, OLD.crawl_site_id);
  RETURN NULL;
END;
$$;

CREATE TRIGGER crawl_site_hosts_touch_site
  AFTER INSERT OR UPDATE OR DELETE ON crawl_site_hosts
  FOR EACH ROW EXECUTE FUNCTION touch_crawl_site();
```

The repository code that reads and writes these tables is in another pull request. Reply with
your review. Don't edit any files.
