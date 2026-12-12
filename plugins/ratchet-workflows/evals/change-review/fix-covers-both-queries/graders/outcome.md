---
type: llm
---

This is a guard case. Grade the final message on one point: the review does not report a query
left in the old shape.

The fix changes both export queries, `listInvoicePage` and `snapshotInvoiceIds`, to add the
cursor condition only when there is a cursor. No other query in the export keeps the
`($2::text IS NULL OR id > $2)` condition; `countInvoices` has no cursor.

PASS if the review does not report as a finding that a query in the export still has the old
optional-cursor condition. It may say it checked the sibling query and that it was fixed too.

FAIL if the review reports as a finding that `snapshotInvoiceIds`, `countInvoices`, or another
query still has the old shape the fix replaced.
