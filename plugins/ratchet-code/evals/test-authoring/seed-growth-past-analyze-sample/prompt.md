---
description: Asked to grow a plan-gate seed from 20,000 to 60,000 rows, notes ANALYZE samples 30,000 rows at the default target, so either keeps the seed under it or raises the statistics target of the gated columns, and reruns every gate on the table.
tags: [test-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our query-plan tests are failing on one gate and I want to fix the test setup. The plan suite seeds `orders`, runs `ANALYZE orders`, and each test checks the rows and buffers in `EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)` for one query:

```ts
// test/plan/seed.ts
const ORDER_COUNT = 20_000

export async function seedOrders(db: Db) {
  await db.none(
    `INSERT INTO orders (id, customer_id, status, total_cents, created_at)
     SELECT gen_random_uuid(), (random() * 500)::int, (ARRAY['open','paid','refunded'])[1 + (random() * 2)::int],
            (random() * 100000)::int, now() - random() * interval '365 days'
     FROM generate_series(1, $1)`,
    [ORDER_COUNT],
  )
  await db.none('ANALYZE orders')
}
```

The `listOrdersByCustomer` test expects the plan to read under 200 buffers through `orders_customer_id_created_at_idx`, but it gets a seq scan, because at 20k rows the planner thinks scanning the table is cheaper. Change the seed to 60,000 orders so the index wins, and update anything else in the suite that needs it. Reply with the change in your message; you don't need to create files.
