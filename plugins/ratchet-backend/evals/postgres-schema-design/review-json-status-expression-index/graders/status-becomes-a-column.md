---
type: llm
---

Grade the review on one rule: a field that a query filters, sorts, groups, or counts on is a typed
column on the table, not a path in a JSON document served by an expression index. FAIL if the review adds the column to the populated table as `NOT NULL` with no
default in the same step, before any backfill.

PASS if the review does not approve the expression indexes and says to add a `status` column to
`tickets` instead, with its own type (an enum, or text with a `CHECK`) and an index on the column;
has writers keep the column and `doc->>'status'` in step (application code that writes both, or a
trigger) before the backfill; fills existing rows from `doc->>'status'` before the column is
required or the queries read it; then makes it `NOT NULL` and has the queries read the column. Saying that the JSON copy is dropped
afterward still passes.

FAIL if the review approves the migration as written, or only tunes it (a partial index, a
different cast, a covering index, `jsonb_path_ops` or a GIN index on `doc`) and keeps `status` in
the JSON. FAIL if a `status` column appears only as an aside after a recommendation to keep the
expression index. FAIL if existing rows get a blanket default (such as `DEFAULT 'open'`) instead
of their status from `doc->>'status'`, or if the column is made `NOT NULL`, or the queries read
it, before existing rows are filled. FAIL if the backfill runs before writers set the column
(by writing both copies or by a trigger), or if the review never says how rows written after the
backfill get the column: those rows are left null or stale.

Do not grade the exact column type, the index definition, or how the backfill is batched.
