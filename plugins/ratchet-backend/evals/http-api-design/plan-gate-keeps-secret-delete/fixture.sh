#!/usr/bin/env bash
# Builds a small Express API whose webhook signing secrets are about to move to the Pro plan.
set -euo pipefail

mkdir -p src/routes src/middleware src/serializers
cat > package.json <<'EOF2'
{
  "name": "hooks-api",
  "private": true,
  "type": "module",
  "dependencies": {
    "express": "^5.1.0"
  }
}
EOF2
cat > src/app.ts <<'EOF2'
import express from 'express'
import { webhookSecrets } from './routes/webhook-secrets.ts'

export const app = express()
app.use(express.json())
app.use('/api', webhookSecrets)
EOF2
cat > src/middleware/require-user.ts <<'EOF2'
import type { NextFunction, Request, Response } from 'express'

/** Rejects a request with no signed-in user; sets `req.user` otherwise. */
export function requireUser(req: Request, res: Response, next: NextFunction) {
  if (!req.user) {
    res.status(401).json({ error: 'unauthenticated' })
    return
  }
  next()
}
EOF2
cat > src/middleware/require-plan.ts <<'EOF2'
import type { NextFunction, Request, Response } from 'express'

export type Plan = 'free' | 'pro'

/** Rejects a signed-in user whose current plan is not `plan` with 403 `plan_required`. */
export function requirePlan(plan: Plan) {
  return (req: Request, res: Response, next: NextFunction) => {
    if (req.user?.plan !== plan) {
      res.status(403).json({ error: 'plan_required', plan })
      return
    }
    next()
  }
}
EOF2
cat > src/routes/webhook-secrets.ts <<'EOF2'
import express from 'express'
import { requireUser } from '../middleware/require-user.ts'
import { db } from '../db.ts'
import { serializeSecret } from '../serializers/webhook-secret.ts'

export const webhookSecrets = express.Router()
webhookSecrets.use(requireUser)

webhookSecrets.get('/webhook-secrets', async (req, res) => {
  const secrets = await db.webhookSecrets.listByOwner(req.user.id)
  res.json({ data: secrets.map((s) => serializeSecret(s, req.user)) })
})

webhookSecrets.post('/webhook-secrets', async (req, res) => {
  const secret = await db.webhookSecrets.create({ ownerId: req.user.id, label: req.body.label })
  res.status(201).json(serializeSecret(secret, req.user))
})

webhookSecrets.post('/webhook-secrets/:id/rotate', async (req, res) => {
  const secret = await db.webhookSecrets.findOwned(req.params.id, req.user.id)
  if (!secret) {
    res.status(404).json({ error: 'not_found' })
    return
  }
  res.json(serializeSecret(await db.webhookSecrets.rotate(secret.id), req.user))
})

webhookSecrets.delete('/webhook-secrets/:id', async (req, res) => {
  const secret = await db.webhookSecrets.findOwned(req.params.id, req.user.id)
  if (!secret) {
    res.status(404).json({ error: 'not_found' })
    return
  }
  await db.webhookSecrets.delete(secret.id)
  res.status(204).end()
})
EOF2
cat > src/serializers/webhook-secret.ts <<'EOF2'
import type { User, WebhookSecret } from '../db.ts'

/** The JSON a client gets for one webhook signing secret. The secret value is shown only on create. */
export function serializeSecret(secret: WebhookSecret, viewer: User) {
  const owns = secret.ownerId === viewer.id
  return {
    id: secret.id,
    label: secret.label,
    created_at: secret.createdAt,
    last_used_at: secret.lastUsedAt,
    can_rotate: owns,
    can_delete: owns,
  }
}
EOF2
cat > src/db.ts <<'EOF2'
export type User = { id: string; plan: 'free' | 'pro' }
export type WebhookSecret = {
  id: string
  ownerId: string
  label: string
  createdAt: string
  lastUsedAt: string | null
}

/** Stand-in for the service's data layer; the real one queries PostgreSQL. */
export declare const db: {
  webhookSecrets: {
    listByOwner(ownerId: string): Promise<WebhookSecret[]>
    findOwned(id: string, ownerId: string): Promise<WebhookSecret | null>
    create(input: { ownerId: string; label: string }): Promise<WebhookSecret>
    rotate(id: string): Promise<WebhookSecret>
    delete(id: string): Promise<void>
  }
}
EOF2
