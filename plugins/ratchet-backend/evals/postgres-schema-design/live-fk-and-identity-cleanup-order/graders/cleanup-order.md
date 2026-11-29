---
type: llm
---

Grade the purge function in the final message on one rule: a retained identity is deleted only
after the live `accounts` row is gone and the history that references it is gone.

PASS if the function does not delete the `account_identities` row while the `accounts` row still
exists or while `account_changes` rows that reference it can still exist. The `accounts` row must
be deleted first, in the function or before it. For the history, the referencing `account_changes`
rows must be deleted, not only aged, before the identity delete runs, because a row that is still
there blocks the delete on `RESTRICT` whatever its age. Any of: the function deletes the expired
ledger rows first and says why that is allowed; it leaves the identity for a later sweep that
deletes it after the ledger rows have expired and been deleted by the retention job; or it
deletes the identity only for identities that no `account_changes` row references any more.
Waiting 400 days with no step that removes or checks the rows is not enough.

FAIL if the function deletes the `account_identities` row in the same run as the account's
deletion with no handling of the `account_changes` rows that reference it, which fails on
`RESTRICT` or loses the history.

Do not grade the foreign keys of `webhook_endpoints` or the rest of the function's shape.
