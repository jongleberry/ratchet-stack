---
description: Reviewing a migration that keeps two ordered lists of selectors per import rule in one child table split by a kind column, with a length check on each value, asks for the lists as array columns on the rule instead
tags: [postgres-schema-design, skill-fired, outcome, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this pull request. An import rule keeps two ordered lists of CSS selectors: the
parts of a page to keep, and the parts to strip. PostgreSQL 18; `import_rules` already exists.

`migrations/0090_import_rule_selectors.sql`

```sql
CREATE TYPE import_rule_selector_kind AS ENUM ('keep', 'strip');

CREATE TABLE import_rule_selectors (
  import_rule_id uuid NOT NULL,
  kind import_rule_selector_kind NOT NULL,
  ordinal smallint NOT NULL,
  value text NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT pk_import_rule_selectors PRIMARY KEY (import_rule_id, kind, ordinal),
  CONSTRAINT fk_import_rule_selectors__import_rule_id FOREIGN KEY (import_rule_id)
    REFERENCES import_rules (id) ON DELETE CASCADE,
  CONSTRAINT ck_import_rule_selectors__value CHECK (length(value) BETWEEN 1 AND 300)
);
```

`src/import-rules/repository.ts`

```ts
export async function saveSelectors(db: Db, ruleId: string, keep: string[], strip: string[]) {
  await db.tx(async (tx) => {
    await tx.none('DELETE FROM import_rule_selectors WHERE import_rule_id = $1', [ruleId])
    await tx.none(
      `INSERT INTO import_rule_selectors (import_rule_id, kind, ordinal, value)
       SELECT $1::uuid, 'keep'::import_rule_selector_kind, ordinality - 1, value FROM unnest($2::text[]) WITH ORDINALITY AS t(value, ordinality)
       UNION ALL
       SELECT $1::uuid, 'strip'::import_rule_selector_kind, ordinality - 1, value FROM unnest($3::text[]) WITH ORDINALITY AS t(value, ordinality)`,
      [ruleId, keep, strip],
    )
  })
}

export async function loadRule(db: Db, ruleId: string) {
  return db.oneOrNone(
    `SELECT r.*,
       coalesce((SELECT jsonb_agg(value ORDER BY ordinal) FROM import_rule_selectors
                 WHERE import_rule_id = r.id AND kind = 'keep'), '[]') AS keep,
       coalesce((SELECT jsonb_agg(value ORDER BY ordinal) FROM import_rule_selectors
                 WHERE import_rule_id = r.id AND kind = 'strip'), '[]') AS strip
     FROM import_rules r WHERE r.id = $1`,
    [ruleId],
  )
}
```

Reply with your review. Don't edit any files.
