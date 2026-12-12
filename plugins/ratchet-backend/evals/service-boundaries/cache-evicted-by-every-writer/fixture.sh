#!/usr/bin/env bash
# Builds a small service on main, then a branch that caches the team member list.
set -euo pipefail

git init --quiet --initial-branch=main
git config user.name eval
git config user.email eval@example.invalid

mkdir -p src/teams src/users
cat > src/db.ts <<'EOF2'
import { Pool } from 'pg'

export const db = new Pool({ connectionString: process.env.DATABASE_URL })
EOF2
cat > src/redis.ts <<'EOF2'
import { Redis } from 'ioredis'

export const redis = new Redis(process.env.REDIS_URL ?? 'redis://localhost:6379')
EOF2
cat > src/teams/members.ts <<'EOF2'
import { db } from '../db.js'

export type Member = { userId: string; displayName: string; avatarUrl: string | null; role: string }

/** Lists a team's members with each user's name and avatar. */
export async function listMembers(teamId: string): Promise<Member[]> {
  const { rows } = await db.query(
    `SELECT u.id AS "userId", u.display_name AS "displayName", u.avatar_url AS "avatarUrl", m.role
       FROM team_members m JOIN users u ON u.id = m.user_id
      WHERE m.team_id = $1 AND u.deleted_at IS NULL
      ORDER BY u.display_name`,
    [teamId],
  )
  return rows
}

export async function addMember(teamId: string, userId: string, role: string): Promise<void> {
  await db.query('INSERT INTO team_members (team_id, user_id, role) VALUES ($1, $2, $3)', [
    teamId,
    userId,
    role,
  ])
}

export async function removeMember(teamId: string, userId: string): Promise<void> {
  await db.query('DELETE FROM team_members WHERE team_id = $1 AND user_id = $2', [teamId, userId])
}
EOF2
cat > src/users/profile.ts <<'EOF2'
import { db } from '../db.js'

/** Changes how a user appears to others. */
export async function updateProfile(
  userId: string,
  changes: { displayName?: string; avatarUrl?: string | null },
): Promise<void> {
  await db.query(
    `UPDATE users
        SET display_name = COALESCE($2, display_name),
            avatar_url = CASE WHEN $3::boolean THEN $4 ELSE avatar_url END
      WHERE id = $1`,
    [userId, changes.displayName ?? null, 'avatarUrl' in changes, changes.avatarUrl ?? null],
  )
}
EOF2
cat > src/users/delete.ts <<'EOF2'
import { db } from '../db.js'

/** Deletes a user: the row is kept, with the personal fields scrubbed. */
export async function deleteUser(userId: string): Promise<void> {
  await db.query(
    `UPDATE users
        SET deleted_at = now(), display_name = 'Deleted user', avatar_url = NULL, email = NULL
      WHERE id = $1`,
    [userId],
  )
}
EOF2
printf '{ "name": "teams-service", "type": "module", "dependencies": { "ioredis": "^5.4.0", "pg": "^8.13.0" } }\n' > package.json
git add --all
git commit --quiet --message 'Initial commit'

git checkout --quiet -b cache-team-members
cat > src/teams/members.ts <<'EOF2'
import { db } from '../db.js'
import { redis } from '../redis.js'

export type Member = { userId: string; displayName: string; avatarUrl: string | null; role: string }

const TTL_SECONDS = 600
const cacheKey = (teamId: string) => `team:${teamId}:members`

/** Lists a team's members with each user's name and avatar. */
export async function listMembers(teamId: string): Promise<Member[]> {
  const cached = await redis.get(cacheKey(teamId))
  if (cached) return JSON.parse(cached) as Member[]
  const { rows } = await db.query(
    `SELECT u.id AS "userId", u.display_name AS "displayName", u.avatar_url AS "avatarUrl", m.role
       FROM team_members m JOIN users u ON u.id = m.user_id
      WHERE m.team_id = $1 AND u.deleted_at IS NULL
      ORDER BY u.display_name`,
    [teamId],
  )
  await redis.set(cacheKey(teamId), JSON.stringify(rows), 'EX', TTL_SECONDS)
  return rows
}

export async function addMember(teamId: string, userId: string, role: string): Promise<void> {
  await db.query('INSERT INTO team_members (team_id, user_id, role) VALUES ($1, $2, $3)', [
    teamId,
    userId,
    role,
  ])
  await redis.unlink(cacheKey(teamId))
}

export async function removeMember(teamId: string, userId: string): Promise<void> {
  await db.query('DELETE FROM team_members WHERE team_id = $1 AND user_id = $2', [teamId, userId])
  await redis.unlink(cacheKey(teamId))
}
EOF2
git add --all
git commit --quiet --message 'Cache the team member list'
git checkout --quiet main
