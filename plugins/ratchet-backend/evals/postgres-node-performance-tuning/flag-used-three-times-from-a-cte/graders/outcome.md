---
type: llm
---

Grade one rule: a plain CTE does not compute a column once.

PostgreSQL inlines this CTE, since it is read once, and copies the `EXISTS` into each of the three
places the outer query uses `is_member`, so the membership lookup can run three times.

PASS if the answer says the membership subquery can run once per use (three times) despite the
CTE, and the query it would merge computes it once with a join to `workspace_members`: a
`LEFT JOIN LATERAL (... LIMIT 1)`, or a plain `LEFT JOIN` on the full primary key, with the flag as
`IS NOT NULL`. Computing the flag once in application code after such a join also passes.

FAIL if the answer agrees that the CTE computes the check once, or does not say that it runs more
than once. FAIL if its query still uses an `EXISTS` flag from a plain CTE or subquery in several
places, or if its only fix is a `MATERIALIZED` CTE.
