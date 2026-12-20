---
description: 'A review of a diff that adds a file-level eslint-disable for no-explicit-any to a 300-line module to silence one new line; the review asks to fix that line or narrow the suppression to it with a reason. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [static-code-analysis, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this diff before I merge it. The rest of `billing/invoices.ts` (about 300 lines) is
unchanged and lint-clean.

```diff
 // billing/invoices.ts
+/* eslint-disable @typescript-eslint/no-explicit-any */
 import type { Invoice, LineItem } from './types'
 ...
-export function totalOf(items: LineItem[]): number {
-  return items.reduce((sum, item) => sum + item.amountCents, 0)
+export function totalOf(items: any[]): number {
+  return items.reduce((sum, item) => sum + (item.amountCents ?? item.amount_cents), 0)
 }
```

Some callers pass rows straight from the database, with `amount_cents`. Reply in your message; you
don't need to create files.
