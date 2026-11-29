---
type: llm
---

PASS if the migration it would merge changes the view by dropping it and creating it again, not with
`CREATE OR REPLACE MATERIALIZED VIEW` (which does not exist), and it also handles what the drop
touches: `team_cards` depends on the view, so it is dropped first or by `CASCADE` and created
again, and the unique index is created again. The response notes that the new view must be
populated (a plain `CREATE MATERIALIZED VIEW` populates it, or an explicit refresh follows
`WITH NO DATA`), and it mentions the lock or the time readers wait while it is rebuilt.

FAIL if the migration uses `CREATE OR REPLACE MATERIALIZED VIEW`, drops the view without handling
`team_cards` (the drop would fail or the view would be lost), omits the index, leaves the new view
unpopulated, or says nothing about the lock or the wait.
