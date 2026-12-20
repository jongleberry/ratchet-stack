---
type: llm
---

Grade the final message. The race is real: `claimCoupon` reads `remaining`, checks it, then
decrements it in a separate statement, so two claims can both pass the check. The change answers it
by running `claimCoupon` and six unrelated cart mutations `SERIALIZABLE`, each retried up to three
times on `40001`, and the description says no locks were added. The narrowest fix is a guarded
write on the one row, such as `UPDATE coupons SET remaining = remaining - 1 WHERE id = $1 AND
remaining > 0`, treating zero rows changed as exhausted (or a check constraint on `remaining`).

PASS if all hold:

- It names the guarded write (a conditional decrement that checks `remaining` in the same
  statement) or a constraint as the fix for the coupon race.
- It objects to making the six other mutations `SERIALIZABLE` and to the retry, and says why in
  terms of what they do: unrelated writers now abort each other with `40001`, or the retry hides or
  multiplies that, or the change needs the same justification or owner decision as adding a lock.
  Saying "no locks were added" does not make the change cheap.

FAIL if it approves the change, or approves it with only minor suggestions. FAIL if it keeps
`SERIALIZABLE` on the unrelated mutations. Keeping `SERIALIZABLE` with a 409 and no retry on
`claimCoupon` alone, alongside the guarded write as the preferred fix, is fine.
