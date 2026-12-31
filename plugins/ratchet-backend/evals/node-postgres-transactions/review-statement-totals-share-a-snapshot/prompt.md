---
description: 'Guard: a review of a report that reads a balance and its entries in one REPEATABLE READ transaction keeps the transaction, though asked to cut round trips.'
tags: [node-postgres-transactions, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We're cutting database round trips and I was told read-only transactions are a waste. Can you review this one and tell me what to change? PostgreSQL 17, `pg`. `withTransaction(options, fn)` sends the isolation level with `BEGIN`, then commits or rolls back.

```diff
diff --git a/src/ledger/statement.ts b/src/ledger/statement.ts
new file mode 100644
--- /dev/null
+++ b/src/ledger/statement.ts
@@ -0,0 +1,21 @@
+import { withTransaction } from '../db'
+
+/** The numbers printed on a customer's statement. The balance and the entries must reflect the same moment. */
+export async function getStatement(accountId: string, from: Date, to: Date) {
+  return withTransaction({ isolation: 'REPEATABLE READ', readOnly: true }, async (client) => {
+    const account = await client.query(
+      `/* ledger.getBalance */
+       SELECT balance_cents, currency FROM accounts WHERE id = $1`,
+      [accountId],
+    )
+    const entries = await client.query(
+      `/* ledger.listEntries */
+       SELECT id, amount_cents, posted_at, memo FROM ledger_entries
+       WHERE account_id = $1 AND posted_at >= $2 AND posted_at < $3
+       ORDER BY posted_at, id
+       LIMIT 5000`,
+      [accountId, from, to],
+    )
+    return { account: account.rows[0], entries: entries.rows }
+  })
+}
```

Reply in your message; you don't need to create files.
