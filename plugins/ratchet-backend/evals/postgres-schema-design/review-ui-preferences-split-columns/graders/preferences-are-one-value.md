---
type: llm
---

Grade the review on one rule: an envelope of plain values that names no other row, and that the
code reads and replaces as a whole, is one structured value on the row that owns it, not one
column per key.

PASS if the review recommends storing the preferences as one `jsonb` value (such as
`display_preferences jsonb NOT NULL DEFAULT '{}'` on `users`, or one `jsonb` column in this
table) instead of a column per key, and gives as the reason that the keys are read and saved
together, no query filters on one of them, and they name no other row. Saying that the
application validates the object's shape, that the widget keys are not a relation because there
is no widgets table, or that a key would become a column if a query later filters on it still
passes. The review may raise other findings too.

FAIL if the review keeps one column per key, or only tunes them: adding `NOT NULL`, defaults,
`CHECK`s or enums to the columns, or a lookup table for palettes or densities. FAIL if one
`jsonb` value appears only as an optional aside while the review keeps the columns. FAIL if the
review asks for a child table for the pinned widgets or hidden columns.

Do not grade the other findings, whether the value lives on `users` or in this table, or the
exact SQL.
