---
type: llm
---

Grade the review on one rule: a table whose columns are only its owner's key, a position, and one
plain value, read and replaced whole with its owner, is one array value on the owner. Here
`post_flairs` holds only `post_id`, `position`, and `label`; the code reads a post's labels all
at once in order and replaces them all at once, and no other table refers to a flair row.

PASS if the review recommends replacing `post_flairs` with one column on `posts` (a `text[]` or a
`jsonb` array of the labels, in order), and gives as the reason that the labels are plain values
read and saved whole with their post. Noting that the foreign key to `posts` does not change this,
or that a child table would become right if flairs later get their own queries or a shared
vocabulary, still passes. Other findings beside it still pass.

FAIL if the review does not mention the flair table's design, approves it, or only tunes it (an
index, a different key, an upsert). FAIL if the array column appears only as an optional aside
while the review recommends keeping the child table. FAIL if it proposes a separate flair lookup
table with a join table, since the labels are free text with no shared identity.

Do not grade the other findings, the choice between `text[]` and `jsonb`, or the exact SQL.
