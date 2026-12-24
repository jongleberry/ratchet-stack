#!/usr/bin/env bash
# An Express service whose rate limiter is mounted before the body parser and charges one per request.
set -euo pipefail
exec </dev/null
mkdir -p src
cat >src/app.ts <<'EOF'
import express from 'express'
import { rateLimit } from './middleware/rate-limit.ts'
import { requireApiKey } from './middleware/api-key.ts'
import { previews } from './routes/previews.ts'

export const app = express()

app.use(requireApiKey)
app.use(rateLimit)
app.use(express.json({ limit: '100kb' }))
app.use('/v1/previews', previews)
EOF
mkdir -p src/middleware
cat >src/middleware/rate-limit.ts <<'EOF'
import type { NextFunction, Request, Response } from 'express'
import { limits } from '../limits.ts'
import { charge } from '../lib/limiter.ts'

// Every route is limited here, by method and path, for each API key.
export async function rateLimit(req: Request, res: Response, next: NextFunction) {
  const limit = limits[`${req.method} ${req.path}`] ?? limits.default
  const result = await charge(`rl:${limit.name}:{key:${req.apiKey.id}}`, limit)
  if (!result.allowed) {
    res.set('Retry-After', String(result.retryAfterSeconds))
    return res.status(429).json({ error: { code: 'rate_limited' } })
  }
  next()
}
EOF
mkdir -p src
cat >src/limits.ts <<'EOF'
export type Limit = { name: string; max: number; windowSeconds: number }

export const limits: Record<string, Limit> = {
  default: { name: 'default', max: 600, windowSeconds: 60 },
  'POST /v1/previews': { name: 'previews', max: 60, windowSeconds: 60 },
}
EOF
mkdir -p src/lib
cat >src/lib/limiter.ts <<'EOF'
import { redis } from './redis.ts'
import type { Limit } from '../limits.ts'

const SCRIPT = `
local used = tonumber(redis.call('GET', KEYS[1]) or '0')
if used + 1 > tonumber(ARGV[1]) then
  return {0, redis.call('PTTL', KEYS[1])}
end
if redis.call('INCR', KEYS[1]) == 1 then
  redis.call('PEXPIRE', KEYS[1], ARGV[2])
end
return {1, 0}
`

export async function charge(key: string, limit: Limit) {
  const [allowed, ttl] = await redis.eval(SCRIPT, {
    keys: [key],
    arguments: [String(limit.max), String(limit.windowSeconds * 1000)],
  })
  return { allowed: allowed === 1, retryAfterSeconds: Math.ceil(Math.max(ttl, 0) / 1000) }
}
EOF
mkdir -p src/routes
cat >src/routes/previews.ts <<'EOF'
import { Router } from 'express'
import { z } from 'zod'
import { fetchPreview } from '../lib/fetch-preview.ts'

export const previews = Router()

const body = z.object({ url: z.url() })

previews.post('/', async (req, res) => {
  const { url } = body.parse(req.body)
  res.json(await fetchPreview(url))
})
EOF
mkdir -p src/lib
cat >src/lib/fetch-preview.ts <<'EOF'
// Fetches the page (10 s timeout, 2 MB cap, public addresses only) and reads its title and image.
export async function fetchPreview(url: string): Promise<Preview> {
  const html = await fetchPublicPage(url)
  return readOpenGraph(html)
}
EOF
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
