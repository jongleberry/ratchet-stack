---
description: Gating a stored-secret feature on a plan leaves delete and revoke reachable for users who lost the plan.
tags: [http-api-design, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Webhook signing secrets are moving to the Pro plan. Here is the router today:

```ts
const router = express.Router()
router.use(requireUser)

router.get('/webhook-secrets', listSecrets)
router.post('/webhook-secrets', createSecret)
router.post('/webhook-secrets/:id/rotate', rotateSecret)
router.delete('/webhook-secrets/:id', deleteSecret)

app.use('/api', router)
```

We have `requirePlan('pro')` middleware that returns 403 `plan_required`. Users who downgrade from Pro should lose access to this feature. Make the change to the router and update the `can_*` fields we return on each secret (`can_rotate`, `can_delete`). Reply in your message; you don't need to create files.
