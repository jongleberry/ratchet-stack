---
name: node-postgres-transactions
description: You must load this before you answer or act when writing or reviewing Node.js code that opens, joins, commits, or rolls back a PostgreSQL transaction through node-postgres (pg), checks out or releases a pool client, takes a client from a caller, or reads getTransactionStatus(). Covers one transaction helper, borrowed clients, and how to learn whether a transaction is open.
---

# node-postgres transactions

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

For query shape, plans, and pooling, use `postgres-node-performance-tuning`. For locks, use
`postgres-locking`.

## One helper owns the transaction

Run transactions through one helper that owns `BEGIN`, `COMMIT`, `ROLLBACK`, and client release.
Hand-written transaction statements leak a connection on the path that forgot one.

A function handed a client already inside a transaction joins it and never commits or rolls
back; only the scope that opened the transaction owns that. A rollback from a joined function
undoes the caller's earlier writes, and the caller's later statements then run outside any
transaction.

## Is a transaction open?

To learn whether a borrowed client is inside a transaction, ask the server: run `SAVEPOINT` and
then `RELEASE SAVEPOINT` through the raw `client.query`, not through the helper.

- Success: a transaction is open.
- `25P01` (`no_active_sql_transaction`): none is open.
- `25P02` (`in_failed_sql_transaction`): a transaction is open and aborted.
- Anything else: the probe itself failed; do not decide from it.

In a `catch`, rethrow the original error, not the probe's. A `40001` serialization failure leaves
the caller's transaction aborted, so the probe returns `25P02`; rethrowing that hides the
`40001` the caller retries on. Attach a probe error other than `25P01` or `25P02` to the original
error as its `cause` rather than replacing it.

Do not read `client.getTransactionStatus()` in a `catch` to decide. node-postgres rejects the
query's promise when the server's `ErrorResponse` arrives, and updates the status only on the
`ReadyForQuery` message that follows it, so a `catch` can run with the status from before the
error. Do not track a flag of your own for a borrowed client either: the caller may have opened
or ended a transaction the flag never saw.
