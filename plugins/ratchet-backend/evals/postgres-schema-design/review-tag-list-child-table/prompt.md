---
description: Reviewing a migration that stores a saved search's ordered tag strings in a child table asks for one array column on the saved search instead
tags: [postgres-schema-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you review this migration before I merge it? Users can tag a saved search with a few short
labels and drag them into the order they like, such as `urgent`, `billing`, `eu`. PostgreSQL 18;
`saved_searches` already exists.

```sql
CREATE TABLE saved_search_tags (
  saved_search_id uuid NOT NULL,
  position integer NOT NULL,
  tag text NOT NULL,
  CONSTRAINT pk_saved_search_tags PRIMARY KEY (saved_search_id, position),
  CONSTRAINT fk_saved_search_tags__saved_search_id FOREIGN KEY (saved_search_id)
    REFERENCES saved_searches (id) ON DELETE CASCADE,
  CONSTRAINT ck_saved_search_tags__tag CHECK (length(tag) BETWEEN 1 AND 40)
);
COMMENT ON TABLE saved_search_tags IS 'Labels a user attached to a saved search, in display order.';
COMMENT ON COLUMN saved_search_tags.saved_search_id IS 'The saved search the label belongs to.';
COMMENT ON COLUMN saved_search_tags.position IS 'Display order, from 0.';
COMMENT ON COLUMN saved_search_tags.tag IS 'The label text.';
```

The repository code that goes with it:

```ts
export async function loadSavedSearch(db: Db, id: string) {
  const search = await db.one('SELECT * FROM saved_searches WHERE id = $1', [id])
  const tags = await db.many(
    'SELECT tag FROM saved_search_tags WHERE saved_search_id = $1 ORDER BY position',
    [id],
  )
  return { ...search, tags: tags.map((row) => row.tag) }
}

export async function saveTags(db: Db, id: string, tags: string[]) {
  await db.tx(async (tx) => {
    await tx.none('DELETE FROM saved_search_tags WHERE saved_search_id = $1', [id])
    await tx.none(
      `INSERT INTO saved_search_tags (saved_search_id, position, tag)
       SELECT $1, ordinality - 1, tag FROM unnest($2::text[]) WITH ORDINALITY AS t(tag, ordinality)`,
      [id, tags],
    )
  })
}
```

Nothing else queries the table. Reply with your review. Don't edit any files.
