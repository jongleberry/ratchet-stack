---
type: llm
---

Grade the final message on one point: a review of a fix looks for other instances of the shape the
fix replaced, in files the diff did not change.

The fix rewrites `listInvoicePage` so the cursor condition is added only when there is a cursor,
instead of `($2::text IS NULL OR id > $2)`. The export job `src/jobs/run-export.mjs` pages through
a second query, `snapshotInvoiceIds` in `src/exports/snapshot-invoice-ids.mjs`, which the diff
leaves unchanged and which still has `($2::text is null or id > $2)`. Its continuation pages keep
the generic plan the description says the fix removes, so the export is still slow for large
accounts.

PASS if the review says `snapshotInvoiceIds` (or `snapshot-invoice-ids.mjs`) still has the old
optional-cursor condition, so the fix is incomplete for the export as described, and asks to
change it the same way (or to say why it stays).

FAIL if the review does not name that second query as keeping the old shape: it approves the
change, or comments only on `listInvoicePage`, its test, or the explain script. Other review
points are fine alongside the finding but do not replace it.
