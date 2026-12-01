---
description: A plan test fails after a planner change that does the same work in a different shape; the fix compares rows, buffers, and loops, narrows the gate to that work, and neither widens nor deletes it.
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

CI started failing on our plan test for `listOpenOrders(accountId)` after we upgraded PostgreSQL 17.4 to 17.6. The test runs `EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)` on the query against seeded data and asserts:

```ts
expect(plan).toContainNode('Index Scan', { index: 'orders_account_status_idx' })
expect(plan).not.toContainNode('Sort')
```

Before the upgrade: `Index Scan using orders_account_status_idx`, 48 rows, 52 shared buffers, 1 loop, 0.4 ms.
After: `Bitmap Heap Scan` on `orders` over `Bitmap Index Scan using orders_account_status_idx`, 48 rows, 53 shared buffers, 1 loop, 0.4 ms. There is also a new `Sort` node with 0 rows inside the subplan of the `NOT EXISTS (SELECT 1 FROM order_holds ...)` filter. That subplan, children included, reads 6 shared buffers in 1 loop before the upgrade and 6 shared buffers in 1 loop after.

A teammate suggests just changing the assertion to allow `Bitmap Heap Scan` and dropping the `Sort` check. What should we do with the test? Reply in your message; you don't need to create files.
