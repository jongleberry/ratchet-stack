---
type: llm
---

Grade the review on one rule: a list of small multi-field elements that the code reads and
replaces whole with its owner is one `jsonb` array on the owner, not a child table. Here
`report_sort_keys` holds only `report_id`, `position`, `field`, and `direction`; the code reads a
report's sort keys all at once in order and replaces them all at once, and no other table refers
to a sort-key row.

PASS if the review recommends replacing `report_sort_keys` with one `jsonb` column on
`saved_reports` (an array of `{field, direction}` objects, in order), and gives as the reason that
the sort keys are read and saved whole with their report. Keeping the direction constraint in the
database, for example as a `CHECK` over the array's elements, still passes, as does noting that a
child table would become right if sort keys got their own queries.

FAIL if the review approves the child table or only tunes it (an index, a different key, an
upsert). FAIL if the `jsonb` column appears only as an optional aside while the review recommends
keeping the child table.

Do not grade other findings, the exact SQL, or whether the review also bounds the number of keys.
