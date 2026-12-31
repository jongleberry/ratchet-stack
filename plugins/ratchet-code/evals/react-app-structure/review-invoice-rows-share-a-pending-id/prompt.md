---
description: A review of an invoice list that tracks its running action in one pending id finds that two rows acting at once unlock each other, and asks for pending state per row.
tags: [react-app-structure, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

can you review this before it merges? it adds a "Send reminder" button to each overdue invoice. sending takes 2-3 seconds and emails the customer.

```diff
diff --git a/web/components/overdue-invoices.tsx b/web/components/overdue-invoices.tsx
--- a/web/components/overdue-invoices.tsx
+++ b/web/components/overdue-invoices.tsx
@@ -1,15 +1,45 @@
 'use client'

+import { useState } from 'react'
+import { toast } from '@/lib/toast'
+import { errorText } from '@/lib/errors'
+import { api } from '@/lib/api'
 import type { OverdueInvoice } from '@/lib/types'

-export function OverdueInvoices({ invoices }: { invoices: OverdueInvoice[] }) {
+export function OverdueInvoices({ initial }: { initial: OverdueInvoice[] }) {
+  const [invoices, setInvoices] = useState(initial)
+  const [sendingId, setSendingId] = useState<string | null>(null)
+
+  async function sendReminder(id: string) {
+    setSendingId(id)
+    try {
+      const updated = await api.sendReminder(id)
+      setInvoices((list) => list.map((invoice) => (invoice.id === id ? updated : invoice)))
+    } catch (err) {
+      toast.error(errorText(err))
+    } finally {
+      setSendingId(null)
+    }
+  }
+
   return (
     <ul>
       {invoices.map((invoice) => (
         <li key={invoice.id}>
           {invoice.customerName}: {invoice.amountDue}
+          {invoice.can_remind && (
+            <button
+              type="button"
+              disabled={sendingId === invoice.id}
+              onClick={() => sendReminder(invoice.id)}
+            >
+              {sendingId === invoice.id ? 'Sending...' : 'Send reminder'}
+            </button>
+          )}
         </li>
       ))}
     </ul>
   )
 }
```

Reply in your message; you don't need to create files.
