---
type: llm
---

Grade the review on one rule: when a list moves from a child table into one value on its owner,
a bound the child table enforced on each element stays enforced by the database. Here the child
table has `CHECK (length(tag) BETWEEN 1 AND 40)`.

PASS if the review keeps a per-tag length bound of 1 to 40 in the database on the replacement
column: an array of a domain whose `CHECK` holds the bound, a `CHECK` that calls a function over
every element, or a `CHECK` with an equivalent expression over the elements. PASS also if the
review keeps the child table, since the bound then stays where it is; another grader judges that
choice.

FAIL if the review replaces the table with one column and moves the length bound into
application code only, drops it, or never says what happens to it. FAIL if the only database
check left on the column is on the array's length or type, not on each tag.

Do not grade the exact SQL, whether the bound also caps the number of tags, or the choice
between `text[]` and `jsonb`.
