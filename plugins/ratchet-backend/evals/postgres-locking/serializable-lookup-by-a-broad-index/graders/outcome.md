---
type: llm
---

Grade the code and tests in the final message. The lookup by `merchant_id` tracks every hold of
that merchant, so any insert for the merchant conflicts. The fix narrows what the `SERIALIZABLE`
transaction reads without weakening what it checks.

PASS if all of these hold:

1. The hold's id is found before the `SERIALIZABLE` transaction starts, and the transaction reads
   (or conditionally updates) that hold by its primary key.
2. Inside the transaction, the code re-checks that the hold is still `held`, and still checks
   `merchants.frozen_at`. The amount paid comes from the row read or updated inside the transaction.
3. A stale id is handled: when the hold found earlier is no longer `held`, the code either looks
   the ref up again before it reports the hold as not found, or returns a distinct conflict (409)
   that says the hold changed, so the caller can try again. Reporting it as not found with no
   second lookup fails this point, because the ref may have been reissued.
4. A test makes the candidate stale between the two reads (cancelled, or cancelled and reissued)
   and asserts the outcome.

FAIL if any point is missing. FAIL if it adds an index to `holds`, drops `SERIALIZABLE`, takes a
row or advisory lock as the fix, or adds a retry on `40001`.
