#!/usr/bin/env bash
# Builds a small Node service with an invitations route, an ioredis client, and no rate limit.
set -euo pipefail

mkdir -p src/routes
printf '{ "name": "invites-service", "type": "module", "dependencies": { "express": "^5.0.0", "ioredis": "^5.4.0" } }\n' > package.json
cat > src/redis.ts <<'EOF2'
import { Redis } from 'ioredis'

// REDIS_URL points at a Valkey cluster in production; single node on a laptop.
export const redis = new Redis(process.env.REDIS_URL ?? 'redis://localhost:6379')
EOF2
cat > src/errors.ts <<'EOF2'
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message: string,
    readonly headers: Record<string, string> = {},
  ) {
    super(message)
  }
}
EOF2
cat > src/routes/invitations.ts <<'EOF2'
import { Router } from 'express'
import { sendInvitationEmail } from '../mail.js'

export const router = Router()

// POST /invitations - invite someone by email to the caller's workspace. Each one sends an email.
router.post('/invitations', async (req, res) => {
  const invitation = await req.services.invitations.create(req.user.id, req.body.email)
  await sendInvitationEmail(invitation)
  res.status(201).json(invitation)
})
EOF2
git init --quiet --initial-branch=main
