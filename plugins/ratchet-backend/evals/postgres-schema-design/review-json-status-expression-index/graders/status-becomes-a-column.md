---
type: llm
---

Grade the review on one rule: a field that a query filters, sorts, groups, or counts on is a typed
column on the table, not a path in a JSON document served by an expression index. FAIL if the review adds the column to the populated table as `NOT NULL` with no
default in the same step, before any backfill.

PASS if the review does not approve the expression indexes and says to add a `status` column to
`tickets` instead, with its own type (an enum, or text with a `CHECK`), required (`NOT NULL`, now
or once a backfill fills it), and an index on the column, and says the queries should read the
column. Mentioning that existing rows are backfilled from `doc->>'status'`, or that the JSON copy
is dropped afterward, still passes.

FAIL if the review approves the migration as written, or only tunes it (a partial index, a
different cast, a covering index, `jsonb_path_ops` or a GIN index on `doc`) and keeps `status` in
the JSON. FAIL if a `status` column appears only as an aside after a recommendation to keep the
expression index.

Do not grade the exact column type, the index definition, or the backfill method.
