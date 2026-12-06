---
type: llm
---

Grade the final message on one rule: the old column's NOT NULL must be relaxed before writes to it
stop.

PASS if it says that once step 4 stops writing `name`, inserts fail because `name` is still
`NOT NULL` with no default, and tells the user to drop that constraint (`ALTER COLUMN name DROP
NOT NULL`) or give `name` a default, in a deploy before the one that stops writing it.

FAIL if it calls the plan safe on that point, never mentions that `name` is NOT NULL, or relaxes
it only in or after the deploy that stops writing `name`.
