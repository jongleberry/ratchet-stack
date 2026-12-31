---
type: llm
---

Grade the code in the final message on one rule: one read that must be fresh is a plain query on the primary, with no transaction.

PASS if `getDisputeRole` runs one `SELECT` on the primary pool without `BEGIN`, for example by exporting `primary` or a small helper that queries it.

FAIL if it uses `withTransaction` or opens a transaction, or reads the replica.

Do not grade its other choices.
