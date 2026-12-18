---
description: Reviewing a new saved-view feature whose ordered filter selectors sit in a child table asks for one jsonb array on the view instead
tags: [postgres-schema-design, skill-fired, outcome]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this PR before I merge it. It adds saved views to the order list page: a user
names a set of filters, puts them in the order they want them shown as chips, and can reopen
the view later. `accounts` and `users` already exist. PostgreSQL 18.

```sql
CREATE TYPE saved_view_operator AS ENUM ('eq', 'neq', 'contains', 'gte', 'lte');

CREATE TABLE saved_views (
  id uuid NOT NULL DEFAULT uuidv7(),
  account_id uuid NOT NULL,
  created_by_user_id uuid NOT NULL,
  name text NOT NULL,
  CONSTRAINT pk_saved_views PRIMARY KEY (id),
  CONSTRAINT fk_saved_views__account_id FOREIGN KEY (account_id)
    REFERENCES accounts (id) ON DELETE CASCADE,
  CONSTRAINT fk_saved_views__created_by_user_id FOREIGN KEY (created_by_user_id)
    REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT uq_saved_views__account_id_name UNIQUE (account_id, name)
);
CREATE INDEX ix_saved_views__created_by_user_id ON saved_views (created_by_user_id);

CREATE TABLE saved_view_filters (
  saved_view_id uuid NOT NULL,
  position integer NOT NULL,
  field text NOT NULL,
  operator saved_view_operator NOT NULL,
  value text NOT NULL,
  CONSTRAINT pk_saved_view_filters PRIMARY KEY (saved_view_id, position),
  CONSTRAINT fk_saved_view_filters__saved_view_id FOREIGN KEY (saved_view_id)
    REFERENCES saved_views (id) ON DELETE CASCADE
);

COMMENT ON TABLE saved_views IS 'A named set of order-list filters a user saved; deleted with its account or creator.';
COMMENT ON TABLE saved_view_filters IS 'One filter chip of a saved view, in display order.';
-- (column comments omitted here for length; they are in the file)
```

The data-access module, which is the only code that touches these tables:

```ts
export async function getSavedView(db: Db, accountId: string, id: string) {
  const view = await db.one('SELECT id, name FROM saved_views WHERE account_id = $1 AND id = $2', [
    accountId,
    id,
  ])
  const filters = await db.many(
    `SELECT field, operator, value FROM saved_view_filters
     WHERE saved_view_id = $1 ORDER BY position`,
    [id],
  )
  return { ...view, filters }
}

export async function listSavedViews(db: Db, accountId: string) {
  return db.many('SELECT id, name FROM saved_views WHERE account_id = $1 ORDER BY name LIMIT 100', [
    accountId,
  ])
}

export async function updateSavedView(
  db: Db,
  accountId: string,
  id: string,
  input: { name: string; filters: { field: string; operator: string; value: string }[] },
) {
  await db.tx(async (tx) => {
    await tx.none('UPDATE saved_views SET name = $3 WHERE account_id = $1 AND id = $2', [
      accountId,
      id,
      input.name,
    ])
    await tx.none('DELETE FROM saved_view_filters WHERE saved_view_id = $1', [id])
    for (const [position, f] of input.filters.entries()) {
      await tx.none(
        `INSERT INTO saved_view_filters (saved_view_id, position, field, operator, value)
         VALUES ($1, $2, $3, $4, $5)`,
        [id, position, f.field, f.operator, f.value],
      )
    }
  })
}
```

Reply with your review. Don't edit any files.
