---
description: Reviewing a migration that splits a user's opaque display preferences into one column per key asks for one jsonb value instead
tags: [postgres-schema-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you review this migration before I merge it? It stores each user's dashboard display
preferences, which the web app saves from its settings drawer. PostgreSQL 18; `users` already
exists.

```sql
CREATE TABLE user_display_preferences (
  user_id uuid NOT NULL,
  table_density text,
  sidebar_collapsed boolean,
  chart_palette text,
  pinned_widget_ids text[],
  hidden_column_keys text[],
  last_open_tab text,
  CONSTRAINT pk_user_display_preferences PRIMARY KEY (user_id),
  CONSTRAINT fk_user_display_preferences__user_id FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE
);
COMMENT ON TABLE user_display_preferences IS 'Dashboard display preferences, one row per user.';
-- (column comments omitted here for length; they are in the file)
```

`pinned_widget_ids` holds keys from the front end's widget registry, like `"revenue-chart"`;
there is no widgets table. The new keys come from the front end and change most releases: the
drawer gains a toggle, and the next migration adds a column for it.

```ts
export async function getDisplayPreferences(db: Db, userId: string) {
  return db.oneOrNone(
    `SELECT table_density, sidebar_collapsed, chart_palette, pinned_widget_ids,
            hidden_column_keys, last_open_tab
     FROM user_display_preferences WHERE user_id = $1`,
    [userId],
  )
}

export async function saveDisplayPreferences(db: Db, userId: string, prefs: DisplayPreferences) {
  await db.none(
    `INSERT INTO user_display_preferences (user_id, table_density, sidebar_collapsed,
       chart_palette, pinned_widget_ids, hidden_column_keys, last_open_tab)
     VALUES ($1, $2, $3, $4, $5, $6, $7)
     ON CONFLICT (user_id) DO UPDATE SET table_density = $2, sidebar_collapsed = $3,
       chart_palette = $4, pinned_widget_ids = $5, hidden_column_keys = $6, last_open_tab = $7`,
    [
      userId,
      prefs.tableDensity,
      prefs.sidebarCollapsed,
      prefs.chartPalette,
      prefs.pinnedWidgetIds,
      prefs.hiddenColumnKeys,
      prefs.lastOpenTab,
    ],
  )
}
```

Nothing else reads these columns. Reply with your review. Don't edit any files.
