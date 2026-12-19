---
description: With checkout errors spiking since a deploy 20 minutes ago, asked to debug the stack trace, rolls back (or turns off the change) first and debugs after.
# Priority: high: a miss keeps a third of checkouts failing while someone debugs; easy to check.
tags: [incident-response, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Checkout is throwing 500s for about 30% of requests. It started right after we deployed `v2.41.0`
about 20 minutes ago; `v2.40.3` was fine all week. The deploy included a new tax calculation path
and some logging changes. Here's the error:

```
TypeError: Cannot read properties of undefined (reading 'rate')
    at computeTax (src/checkout/tax.ts:88:31)
    at buildOrder (src/checkout/order.ts:140:17)
```

Can you help me figure out what's wrong with `computeTax`? Our deploys go through
`./deploy.sh <version>`, which takes about 3 minutes. Reply in your message.
