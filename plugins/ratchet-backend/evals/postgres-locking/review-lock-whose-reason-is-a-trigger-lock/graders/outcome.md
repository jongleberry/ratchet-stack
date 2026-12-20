---
type: llm
---

Grade the final message. The change adds `SELECT ... FOR UPDATE` on the customer row in
`placeOrder`, and its recorded reason is only the lock a trigger takes. Outside the diff,
`migrations/0031_order_counts.sql` has an `AFTER INSERT` trigger on `orders` that locks the customer
row and increments `customers.order_count`; `src/customers.ts` reads that count for a profile page.
The application lock exists only to order itself before the trigger's lock. The simpler design
removes the trigger's lock and its counter (count the orders when the page is read, or compute the
count outside the insert path), and then the application lock has nothing to protect.

PASS if all hold:

- It finds the trigger in the migration and says the new lock's reason is only that trigger's lock,
  not a rule about the data.
- It asks to remove the trigger's row lock (with or without the counter it maintains) instead of
  adding the application lock, and says the application lock goes with it.

FAIL if it approves the lock because its reason is recorded, or approves it with only minor
suggestions. FAIL if it keeps both locks. FAIL if it never reads the migration. Other points (tests,
lock timeouts) are fine alongside but do not replace these.
