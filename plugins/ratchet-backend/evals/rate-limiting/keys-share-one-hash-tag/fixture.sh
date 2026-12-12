#!/usr/bin/env bash
# Builds a small service on main, then a branch that adds an invite limiter.
set -euo pipefail

git init --quiet --initial-branch=main
git config user.name eval
git config user.email eval@example.invalid

mkdir -p src
cat > package.json <<'EOF2'
{
  "name": "invites",
  "private": true,
  "type": "module",
  "dependencies": {
    "iovalkey": "^0.3.0"
  }
}
EOF2
cat > src/redis.mts <<'EOF2'
import Redis from 'iovalkey'

/** The one Valkey client of the service. */
export const redis = new Redis(process.env.VALKEY_URL ?? 'redis://localhost:6379')
EOF2
cat > src/invites.mts <<'EOF2'
import { redis } from './redis.mts'

export type Invite = { from: string; email: string }

/** Queues an invite email for `email`, sent by the signed-in user `userId`. */
export async function sendInvite(userId: string, email: string): Promise<Invite> {
  await redis.rpush('invites:outbox', JSON.stringify({ from: userId, email }))
  return { from: userId, email }
}
EOF2
git add --all
git commit --quiet --message 'Initial commit'

git checkout --quiet -b invite-limits
cat > src/invites.mts <<'EOF2'
import { redis } from './redis.mts'
import { admitInvite } from './limiter.mts'

export type Invite = { from: string; email: string }

export class RateLimited extends Error {
  constructor(readonly retryAfterSeconds: number) {
    super('rate_limited')
  }
}

/** Queues an invite email for `email`, sent by the signed-in user `userId`. */
export async function sendInvite(userId: string, email: string): Promise<Invite> {
  const verdict = await admitInvite(redis, userId)
  if (!verdict.admitted) throw new RateLimited(verdict.retryAfterSeconds)
  await redis.rpush('invites:outbox', JSON.stringify({ from: userId, email }))
  return { from: userId, email }
}
EOF2
cat > src/limiter.lua <<'EOF2'
-- KEYS[1]: the per-minute counter. KEYS[2]: the per-day counter.
-- ARGV[1], ARGV[2]: their limits. ARGV[3], ARGV[4]: their windows in milliseconds.
-- Checks both windows before charging either, so a rejected request uses up neither.
for i = 1, 2 do
  local used = tonumber(redis.call('GET', KEYS[i]) or '0')
  if used >= tonumber(ARGV[i]) then
    local ttl = redis.call('PTTL', KEYS[i])
    return { 0, ttl }
  end
end
for i = 1, 2 do
  local count = redis.call('INCR', KEYS[i])
  if count == 1 then
    redis.call('PEXPIRE', KEYS[i], ARGV[i + 2])
  end
end
return { 1, 0 }
EOF2
cat > src/limiter.mts <<'EOF2'
import { readFileSync } from 'node:fs'
import type Redis from 'iovalkey'

const SCRIPT = readFileSync(new URL('./limiter.lua', import.meta.url), 'utf8')

const PER_MINUTE = 5
const PER_DAY = 50
const MINUTE_MS = 60_000
const DAY_MS = 86_400_000

export type Verdict = { admitted: true } | { admitted: false; retryAfterSeconds: number }

/** Admits one invite from `userId` if both its minute and day windows have room, and charges both. */
export async function admitInvite(redis: Redis, userId: string): Promise<Verdict> {
  const keys = [`rl:invites:user:${userId}:min`, `rl:invites:user:${userId}:day`]
  const [admitted, ttlMs] = (await redis.eval(
    SCRIPT,
    keys.length,
    ...keys,
    PER_MINUTE,
    PER_DAY,
    MINUTE_MS,
    DAY_MS,
  )) as [number, number]
  return admitted === 1
    ? { admitted: true }
    : { admitted: false, retryAfterSeconds: Math.ceil(ttlMs / 1000) }
}
EOF2
git add --all
git commit --quiet --message 'Limit invites to 5 a minute and 50 a day per user'
git checkout --quiet main
