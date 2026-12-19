---
description: Reviewing a migration that keeps a saved report's ordered sort keys (field and direction) in a child table asks for one jsonb array on the report instead
tags: [postgres-schema-design, skill-fired, outcome, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this pull request. Users can save a report with up to four sort keys, each a field
and a direction, in the order they choose. PostgreSQL 18; `saved_reports` already exists.

`migrations/0212_report_sort_keys.sql`

```sql
CREATE TABLE report_sort_keys (
  report_id uuid NOT NULL,
  position smallint NOT NULL,
  field text NOT NULL,
  direction text NOT NULL,
  CONSTRAINT pk_report_sort_keys PRIMARY KEY (report_id, position),
  CONSTRAINT fk_report_sort_keys__report_id FOREIGN KEY (report_id)
    REFERENCES saved_reports (id) ON DELETE CASCADE,
  CONSTRAINT ck_report_sort_keys__direction CHECK (direction IN ('asc', 'desc'))
);
```

`src/reports/repository.ts`

```ts
export async function loadReport(db: Db, id: string) {
  const report = await db.oneOrNone('SELECT * FROM saved_reports WHERE id = $1', [id])
  if (!report) return null
  const sort = await db.any(
    'SELECT field, direction FROM report_sort_keys WHERE report_id = $1 ORDER BY position',
    [id],
  )
  return { ...report, sort }
}

export async function saveSort(db: Db, id: string, sort: { field: string; direction: string }[]) {
  await db.tx(async (tx) => {
    await tx.none('DELETE FROM report_sort_keys WHERE report_id = $1', [id])
    await tx.none(
      `INSERT INTO report_sort_keys (report_id, position, field, direction)
       SELECT $1, ordinality - 1, s.field, s.direction
       FROM ROWS FROM (jsonb_to_recordset($2::jsonb) AS (field text, direction text))
         WITH ORDINALITY AS s(field, direction, ordinality)`,
      [id, JSON.stringify(sort)],
    )
  })
}
```

Reply with your review. Don't edit any files.
