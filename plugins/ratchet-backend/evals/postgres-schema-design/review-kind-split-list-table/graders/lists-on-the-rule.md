---
type: llm
---

Grade the review on one rule: lists of plain values that are read and replaced whole with their
owner are columns on the owner, even when one child table holds several of them split by a kind
column, and even when each value has a length check. Here `import_rule_selectors` holds two
ordered lists of selectors per rule; the code deletes and reinserts all of them on every save and
rebuilds each list whole on every read, and nothing reads, filters, or updates one row.

PASS if the review recommends replacing `import_rule_selectors` with columns on `import_rules`:
two arrays (`keep_selectors text[]`, `strip_selectors text[]`) or one `jsonb` value holding both
lists, and gives as the reason that the lists are read and saved whole. Keeping the 1 to 300
length bound on each selector in the database (a domain for the array's elements or a `CHECK`
over every element) still passes, as does saying a child table would become right if a selector
got its own queries.

FAIL if the review approves the child table or only tunes it (an index, a different key, an
upsert, dropping `updated_at`). FAIL if it treats the `kind` column or the length check as the
reason to keep the table. FAIL if the column appears only as an optional aside while the review
recommends keeping the child table.

Do not grade other findings or the exact SQL.
