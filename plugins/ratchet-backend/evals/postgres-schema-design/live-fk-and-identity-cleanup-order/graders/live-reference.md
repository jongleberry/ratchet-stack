---
type: llm
---

Grade the SQL in the final message on one rule: a foreign key from a live row points at the live
table, not at the retained-identity table.

PASS if the `webhook_endpoints` table references `accounts` (the live table) and has no foreign
key to `account_identities`.

FAIL if `webhook_endpoints` has a foreign key to `account_identities`, whether or not it also
references `accounts`.

Do not grade the other columns, the constraint names, the indexes, or the purge function.
