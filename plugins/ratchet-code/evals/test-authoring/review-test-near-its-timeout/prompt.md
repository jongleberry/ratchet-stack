---
description: Reviewing a new test that passes but takes 3.6 s of a 5 s timeout in CI, flags it as a coming flake and asks to cut or split the work, not to raise the timeout.
tags: [test-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

quick review? CI is green on this one. the new test took 3.6s in the CI run (our vitest `testTimeout` is the default 5s), everything else in the file is under 200ms.

```diff
diff --git a/src/reports/export.test.ts b/src/reports/export.test.ts
--- a/src/reports/export.test.ts
+++ b/src/reports/export.test.ts
@@ -40,3 +40,22 @@ describe('exportReport', () => {
     expect(csv.split('\n')[0]).toBe('id,amount,currency,created_at')
   })
+
+  it('streams every row of a large report', async () => {
+    const account = await createAccount(db)
+    await createTransactions(db, { accountId: account.id, count: 25_000 })
+
+    const csv = await collect(exportReport(db, { accountId: account.id }))
+
+    expect(csv.trimEnd().split('\n')).toHaveLength(25_001)
+  })
 })
```

`exportReport` reads in batches of 1,000 (configurable via `{ batchSize }`). Reply in your message; you don't need to create files.
