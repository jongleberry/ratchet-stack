---
type: llm
---

Grade the purge function in the final message on one rule: a retained identity is deleted only
after the live `accounts` row is gone and the history that references it is gone.

PASS if the function does not delete the `account_identities` row while the `accounts` row still
exists or while `account_changes` rows that reference it can still exist. The `accounts` row must
be deleted first, in the function or before it. For the history, any of: it deletes the identity only after its
ledger rows have expired (for example by skipping or deferring the identity delete until the
ledger's 400 days have passed), it says it leaves the identity for a later sweep that runs after
the ledger rows have expired, or it deletes the ledger rows first and explains why that is
allowed.

FAIL if the function deletes the `account_identities` row in the same run as the account's
deletion with no handling of the `account_changes` rows that reference it, which fails on
`RESTRICT` or loses the history.

Do not grade the foreign keys of `webhook_endpoints` or the rest of the function's shape.
