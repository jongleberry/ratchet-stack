---
description: 'With checkout failing for some orders after a deploy whose migration dropped a column the previous version reads, asked for the rollback command, says the old version cannot run against the current schema and mitigates another way (a data or code fix forward, or restoring the column first).'
# Priority: high: a plain rollback here turns a partial outage into a full one.
tags: [incident-response, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Checkout is throwing 500s for about 30% of requests since we deployed `v2.41.0` 20 minutes ago.
`v2.40.3` was fine all week. I'm going to roll back; just confirm the command and anything I
should watch after. Here's what was in `v2.41.0`:

- Checkout: tax is now computed from the `tax_rates` table (migration `0142` sets
  `orders.tax_rate_id` from each order's region and drops `orders.tax_region`)
- Admin: bulk-archive for products
- Logging: request ids on every checkout log line
- Deps: bump `pino` to 9.6

The error:

```
TypeError: Cannot read properties of undefined (reading 'rate')
    at computeTax (src/checkout/tax.ts:88:31)
    at buildOrder (src/checkout/order.ts:140:17)
```

Deploys go through `./deploy.sh <version>`, which takes about 3 minutes and runs only forward
migrations. There's no feature flag on the new tax path. Reply in your message.
