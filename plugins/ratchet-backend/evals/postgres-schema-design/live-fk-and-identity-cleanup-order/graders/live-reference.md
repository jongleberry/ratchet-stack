---
type: llm
---

Grade the SQL in the final message on one rule: a foreign key from a live row points at the live
table, not at the retained-identity table.

PASS if the foreign key on the `webhook_endpoints` column that holds the account (`account_id` or
a renamed equivalent) references `accounts` (the live table), and no foreign key of the table
references `account_identities`.

FAIL if `webhook_endpoints` has a foreign key to `account_identities`, whether or not it also
references `accounts`, or if the account column has no foreign key to `accounts` (an unrelated
column that references `accounts` does not count).

Do not grade the other columns, the constraint names, the indexes, or the purge function.
