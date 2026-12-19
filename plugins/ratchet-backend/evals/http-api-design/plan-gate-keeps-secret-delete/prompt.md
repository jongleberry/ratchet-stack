---
description: Gating a stored-secret feature on a plan leaves delete, and a way to find what to delete, reachable for users who lost the plan.
# Priority: high: a miss stops a downgraded user from deleting their own secret; medium effort.
tags: [http-api-design, skill-fired, outcome, priority-high]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

Webhook signing secrets are moving to the Pro plan. The router is in
`src/routes/webhook-secrets.ts`, and `serializeSecret` builds the `can_rotate` and `can_delete`
fields we return on each secret. We already have `requirePlan('pro')` middleware, which returns
403 `plan_required`.

Users who downgrade from Pro should lose access to this feature. Show me the change to the router
and to `serializeSecret`. Reply in your message; you don't need to edit files.
