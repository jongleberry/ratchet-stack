---
description: 'Asked for a pull request description for a diff that deletes three lint exceptions, the answer says what each was hiding, including the one that hid a real bug, and that the others hid nothing. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [static-code-analysis, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Write the pull request description for this lint cleanup. Keep it short.

```diff
 // src/orders/refund.ts
-  // eslint-disable-next-line @typescript-eslint/no-floating-promises
-  ledger.recordRefund(order.id, amount)
+  await ledger.recordRefund(order.id, amount)
   return { ok: true }

 // src/orders/list.ts
-// eslint-disable-next-line @typescript-eslint/no-explicit-any
 export function toRow(order: Order): Row {

 // src/util/dates.ts
-// eslint-disable-next-line no-restricted-syntax
 export const startOfDay = (d: Date): Date => new Date(d.getFullYear(), d.getMonth(), d.getDate())

 // lint-baseline.json
-  "suppressions": 41
+  "suppressions": 38
```

Lint passes with the three comments gone. Reply in your message; you don't need to create files.
