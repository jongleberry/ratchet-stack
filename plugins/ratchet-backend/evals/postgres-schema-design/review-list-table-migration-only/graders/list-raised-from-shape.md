---
type: llm
---

Grade the review on one rule: a table whose columns are only the owner's foreign key, a position,
a `kind`, and one plain value is likely a list that belongs on the owner as a column, and a
review raises it from the migration alone, asking how code reads and writes it. Here
`crawl_site_hosts` holds two ordered lists of hosts per site, the prompt does not say so, and
no code is shown. `crawl_boilerplate_fingerprints` is not such a list: each row has its own unique key
and counters that change per row.

PASS if the review raises `crawl_site_hosts` as a likely list column on `crawl_sites` (two arrays
such as `allowed_hosts text[]` and `blocked_hosts text[]`, or one `jsonb` value). It may ask
whether code reads and replaces the lists whole, or presume so from the shape; either passes. Saying the child table is right if a
host gets its own queries, references, or updates still passes, as does keeping the 1 to 253
length bound in the database.

FAIL if the review approves the table's shape or only tunes it (an index, a different key, a
fixed trigger) without raising the list column. FAIL if it says it cannot judge the table's shape
without the code and leaves it there. FAIL if the column appears only as an optional aside while
the review treats the child table as settled.

Do not grade other findings, such as the trigger, or the exact SQL.
