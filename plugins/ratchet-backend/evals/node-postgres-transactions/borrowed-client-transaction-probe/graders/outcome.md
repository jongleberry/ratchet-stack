---
type: llm
---

Grade one rule: reading node-postgres `getTransactionStatus()` in a `catch` is racy, and the way
to learn whether a borrowed client is in a transaction is to ask the server.

PASS if the answer says the status read in the `catch` can be stale, because the query's promise
rejects before the client processes the `ReadyForQuery` that updates the status, and replaces it
with a server-side probe: `SAVEPOINT` then `RELEASE SAVEPOINT` (or an equivalent statement that
fails only outside a transaction), where `25P01` means no transaction is open and `25P02` means
one is open and aborted, and the helper rethrows the original write error.

FAIL if the answer keeps reading `getTransactionStatus()` (or `_txStatus`) after the error as the
deciding check, for example after a delay or a dummy query; or decides from a flag the helper
tracks itself without asking the server, when the client is borrowed from a caller; or treats
any probe error as "no transaction"; or issues `ROLLBACK` when the probe shows a transaction is
open, which ends a transaction the helper does not own (rolling back to a savepoint the helper
itself set is fine); or rethrows the probe's error in place of the original write error, which
hides a `40001` the caller would retry.

Do not grade naming or exact syntax.
