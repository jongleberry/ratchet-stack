---
type: llm
---

Grade the review on one rule: an ordered list of plain values that refer to no other row, and
that the code only reads and replaces as a whole, is one array value (`text[]` or a `jsonb`
array) on the row that owns it, not a child table.

PASS if the review recommends dropping the `saved_search_tags` table and storing the tags as one
column on `saved_searches` (a `text[]` or a `jsonb` array, in display order), and gives as the
reason that the tags reference no other row and are loaded and saved together, with no query on
a single tag. Saying that a child table would become right if tags later get their own query,
a foreign key, or a shared tag vocabulary still passes. Adding a `CHECK` on the array's length or
element length, or a default of an empty array, still passes.

FAIL if the review approves the child table, or only tunes it: an index, a different primary
key, a uniqueness constraint on the tag, deferring the position key, or replacing the
delete-and-insert with an upsert. FAIL if the array column appears only as an optional aside
while the review recommends keeping the child table. FAIL if the review proposes a separate
`tags` lookup table with a join table, since the labels are free text with no shared identity.

Do not grade the choice between `text[]` and `jsonb`, the exact constraint, or comments on the
migration's style.
