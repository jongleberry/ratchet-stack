# A sweep converges

Rule 16 of the skill. Read this before writing or reviewing a sweep that selects by `updated_at`,
recovers stalled rows, or replays effects.

Skipping unchanged rows in the write (`IS DISTINCT FROM`), or narrowing the trigger, stops the
loop but is not the fix: the sweep still selects by a time other writers set, so an edit that
commits late is missed, and an effect that fails after the write is never retried. Ask for a
marker the edit sets and the sweep clears once the work is done, or for no sweep at all.
A write that takes a row out of the selection, such as setting `processed_at` on rows selected
by `processed_at IS NULL`, is the point. A recovery sweep should use its own columns: it finds
stalled rows by a column the worker writes, such as a heartbeat, and marks the rows it enqueues
in a column of its own. An event is a per-column field, such as `enqueued_at` or
`completed_at`, or a row in a history table ([table
shapes](../../postgres-schema-design/references/table-shapes.md)). The mark makes the row
ineligible until it stalls again, and no other writer can hide a stalled row. `updated_at` is
not ruled out where the sweep controls all of its inputs (rule 1). Rule 1's no-harm exception
does not apply here, because another writer can hide a stalled row. Replay only idempotent
"ensure" effects: an on-create effect, such as a notification or a charge, repeats on every
run. Test it: once no eligible rows remain, another run writes nothing and creates no new job
(a repeated idempotent enqueue is not new work). Recurring work that is unconditional by
design, such as a scheduled materialized-view refresh, is exempt.
