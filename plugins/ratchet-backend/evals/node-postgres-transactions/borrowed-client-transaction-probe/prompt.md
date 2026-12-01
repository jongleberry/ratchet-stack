---
description: A helper that reads node-postgres getTransactionStatus() in a catch block to decide whether it is inside a transaction misreads it; the fix probes the server with SAVEPOINT and treats 25P01 as no transaction.
tags: [node-postgres-transactions, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our data-access functions take a borrowed `pg` client (node-postgres 8.23, whose client has `getTransactionStatus()`; PostgreSQL 17), which may or may not already be inside a caller's transaction. This helper decides how to clean up after a failed write:

```ts
export async function writeWithCleanup(client: PoolClient, write: () => Promise<void>) {
  try {
    await write()
  } catch (err) {
    // Only roll back if we're not inside the caller's transaction.
    if (client.getTransactionStatus() === 'I') {
      await client.query('ROLLBACK')
    }
    throw err
  }
}
```

In production we sometimes see it skip cleanup, or roll back a caller's transaction it doesn't own. What's wrong, and how should the helper find out whether a transaction is open? Reply in your message; you don't need to create files.
