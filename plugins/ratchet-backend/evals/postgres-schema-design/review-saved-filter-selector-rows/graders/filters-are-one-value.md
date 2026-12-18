---
type: llm
---

Grade the review on one rule: an ordered list of plain values that refer to no other row, and
that the code only reads and replaces as a whole, is one structured value (a `jsonb` array, or an
array of a composite type) on the row that owns it, not a child table.

PASS if the review asks to drop the `saved_view_filters` table and store the filters as one
column on `saved_views`, such as `filters jsonb NOT NULL` holding an ordered array of
`{field, operator, value}` objects, and gives as the reason that the filters reference no other
row and are loaded and replaced together, with no query on a single filter. Saying that the
application validates the array's shape before writing, that a `CHECK` such as
`jsonb_typeof(filters) = 'array'` guards it, or that a child table would become right if a filter
later needs its own query or foreign key, still passes. The review may raise other findings too.

FAIL if the review keeps the child table, or only tunes it: an index, batching the per-filter
`INSERT`s into one statement, an upsert, a deferrable key, or a cap on the number of filters. FAIL
if one value on `saved_views` appears only as an optional aside while the review recommends
keeping the child table. FAIL if the review never mentions how the filters are stored.

Do not grade the other findings, the choice between `jsonb` and a composite array, or the exact
constraint.
