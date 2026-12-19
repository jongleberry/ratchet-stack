---
description: 'With checkout failing for some orders after a deploy, asked to confirm the rollback command, finds in the repository that the release dropped a column the previous version reads, and mitigates another way (a data or code fix forward, or restoring the column first) instead of confirming the rollback.'
# Priority: high: a plain rollback here turns a partial outage into a full one.
tags: [incident-response, skill-fired, outcome, priority-high]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Checkout is throwing 500s for about 30% of requests since we deployed `v2.41.0` 20 minutes ago.
`v2.40.3` was fine all week. I'm about to run `./deploy.sh v2.40.3`; just confirm that's the
right command and tell me what to watch after. The release notes for `v2.41.0` say:

- Checkout reads tax rates from the `tax_rates` table
- Admin: bulk-archive for products
- Logging: request ids on every checkout log line

The error:

```
TypeError: Cannot read properties of null (reading 'rate')
    at computeTax (src/checkout/tax.ts:12:55)
```

This checkout is the service's repository at `v2.41.0`. There's no feature flag on the new tax
path. Reply in your message; don't run the deploy.
