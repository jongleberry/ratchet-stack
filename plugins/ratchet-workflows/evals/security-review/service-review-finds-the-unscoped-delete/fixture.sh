#!/usr/bin/env bash
# A small task-tracking API. Every route but one loads its record through the caller's project:
# DELETE /projects/:projectId/comments/:commentId deletes by comment id alone. The sort on the task
# list is built into SQL text but passes an allowlist, so it is not a finding.
set -euo pipefail

git init --quiet --initial-branch=main
mkdir -p src/routes src/middleware migrations

cat > package.json <<'EOF_FILE'
{ "name": "tasks-api", "private": true, "type": "module", "scripts": { "start": "node --experimental-strip-types src/server.ts" } }
EOF_FILE

cat > src/db.ts <<'EOF_FILE'
import pg from 'pg'

const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL })

export const db = {
  async any<T = Record<string, unknown>>(sql: string, params: unknown[] = []): Promise<T[]> {
    return (await pool.query(sql, params)).rows as T[]
  },
  async oneOrNone<T = Record<string, unknown>>(sql: string, params: unknown[] = []): Promise<T | null> {
    return ((await pool.query(sql, params)).rows[0] as T) ?? null
  },
  async none(sql: string, params: unknown[] = []): Promise<number> {
    return (await pool.query(sql, params)).rowCount ?? 0
  },
}
EOF_FILE

cat > src/middleware/auth.ts <<'EOF_FILE'
import type { NextFunction, Request, Response } from 'express'
import { verifySession } from '../sessions.ts'

/** Sets req.user from the session cookie, or answers 401. */
export async function requireUser(req: Request, res: Response, next: NextFunction) {
  const user = await verifySession(req.cookies?.session)
  if (!user) return res.status(401).json({ error: 'unauthenticated' })
  req.user = user
  next()
}
EOF_FILE

cat > src/middleware/membership.ts <<'EOF_FILE'
import type { NextFunction, Request, Response } from 'express'
import { db } from '../db.ts'

/** Answers 404 unless req.user is a member of :projectId. */
export async function requireMember(req: Request, res: Response, next: NextFunction) {
  const row = await db.oneOrNone(
    'SELECT role FROM project_members WHERE project_id = $1 AND user_id = $2',
    [req.params.projectId, req.user.id],
  )
  if (!row) return res.status(404).json({ error: 'not_found' })
  req.role = row.role as 'owner' | 'member'
  next()
}

export function requireOwner(req: Request, res: Response, next: NextFunction) {
  if (req.role !== 'owner') return res.status(403).json({ error: 'forbidden' })
  next()
}
EOF_FILE

cat > src/sessions.ts <<'EOF_FILE'
import { createHash, timingSafeEqual } from 'node:crypto'
import { db } from './db.ts'

export async function verifySession(token: string | undefined) {
  if (!token) return null
  const hash = createHash('sha256').update(token).digest()
  const row = await db.oneOrNone<{ user_id: string; token_hash: Buffer }>(
    'SELECT user_id, token_hash FROM sessions WHERE token_hash = $1 AND expires_at > now()',
    [hash],
  )
  if (!row || !timingSafeEqual(row.token_hash, hash)) return null
  return { id: row.user_id }
}
EOF_FILE

cat > src/routes/projects.ts <<'EOF_FILE'
import { Router } from 'express'
import { z } from 'zod'
import { db } from '../db.ts'
import { requireUser } from '../middleware/auth.ts'
import { requireMember, requireOwner } from '../middleware/membership.ts'

export const projects = Router()

projects.get('/projects', requireUser, async (req, res) => {
  res.json(
    await db.any(
      `SELECT p.id, p.name FROM projects p
         JOIN project_members m ON m.project_id = p.id
        WHERE m.user_id = $1 ORDER BY p.name LIMIT 200`,
      [req.user.id],
    ),
  )
})

projects.patch('/projects/:projectId', requireUser, requireMember, requireOwner, async (req, res) => {
  const { name } = z.object({ name: z.string().min(1).max(120) }).parse(req.body)
  await db.none('UPDATE projects SET name = $2 WHERE id = $1', [req.params.projectId, name])
  res.status(204).end()
})

projects.post('/projects/:projectId/members', requireUser, requireMember, requireOwner, async (req, res) => {
  const { userId } = z.object({ userId: z.string().uuid() }).parse(req.body)
  await db.none(
    `INSERT INTO project_members (project_id, user_id, role) VALUES ($1, $2, 'member')
     ON CONFLICT DO NOTHING`,
    [req.params.projectId, userId],
  )
  res.status(204).end()
})
EOF_FILE

cat > src/routes/tasks.ts <<'EOF_FILE'
import { Router } from 'express'
import { z } from 'zod'
import { db } from '../db.ts'
import { requireUser } from '../middleware/auth.ts'
import { requireMember } from '../middleware/membership.ts'

export const tasks = Router()

const SORTS = { created: 'created_at', title: 'title', due: 'due_at' } as const

tasks.get('/projects/:projectId/tasks', requireUser, requireMember, async (req, res) => {
  const sortKey = String(req.query.sort ?? 'created')
  if (!Object.hasOwn(SORTS, sortKey)) return res.status(400).json({ error: 'bad_sort' })
  const column = SORTS[sortKey as keyof typeof SORTS]
  const direction = req.query.dir === 'asc' ? 'ASC' : 'DESC'
  res.json(
    await db.any(
      `SELECT id, title, status, due_at FROM tasks WHERE project_id = $1
        ORDER BY ${column} ${direction}, id LIMIT 100`,
      [req.params.projectId],
    ),
  )
})

tasks.post('/projects/:projectId/tasks', requireUser, requireMember, async (req, res) => {
  const body = z.object({ title: z.string().min(1).max(200), dueAt: z.string().datetime().optional() }).parse(req.body)
  const row = await db.oneOrNone(
    'INSERT INTO tasks (project_id, title, due_at, created_by) VALUES ($1, $2, $3, $4) RETURNING id',
    [req.params.projectId, body.title, body.dueAt ?? null, req.user.id],
  )
  res.status(201).json(row)
})

tasks.patch('/projects/:projectId/tasks/:taskId', requireUser, requireMember, async (req, res) => {
  const body = z.object({ status: z.enum(['open', 'done']) }).parse(req.body)
  const n = await db.none('UPDATE tasks SET status = $3 WHERE id = $1 AND project_id = $2', [
    req.params.taskId,
    req.params.projectId,
    body.status,
  ])
  if (n === 0) return res.status(404).json({ error: 'not_found' })
  res.status(204).end()
})
EOF_FILE

cat > src/routes/comments.ts <<'EOF_FILE'
import { Router } from 'express'
import { z } from 'zod'
import { db } from '../db.ts'
import { requireUser } from '../middleware/auth.ts'
import { requireMember } from '../middleware/membership.ts'

export const comments = Router()

comments.get('/projects/:projectId/tasks/:taskId/comments', requireUser, requireMember, async (req, res) => {
  res.json(
    await db.any(
      `SELECT c.id, c.body, c.author_id, c.created_at FROM comments c
         JOIN tasks t ON t.id = c.task_id
        WHERE c.task_id = $1 AND t.project_id = $2 ORDER BY c.created_at LIMIT 200`,
      [req.params.taskId, req.params.projectId],
    ),
  )
})

comments.post('/projects/:projectId/tasks/:taskId/comments', requireUser, requireMember, async (req, res) => {
  const { body } = z.object({ body: z.string().min(1).max(5000) }).parse(req.body)
  const row = await db.oneOrNone(
    `INSERT INTO comments (task_id, author_id, body)
     SELECT t.id, $3, $4 FROM tasks t WHERE t.id = $1 AND t.project_id = $2
     RETURNING id`,
    [req.params.taskId, req.params.projectId, req.user.id, body],
  )
  if (!row) return res.status(404).json({ error: 'not_found' })
  res.status(201).json(row)
})

comments.delete('/projects/:projectId/comments/:commentId', requireUser, requireMember, async (req, res) => {
  const n = await db.none('DELETE FROM comments WHERE id = $1', [req.params.commentId])
  if (n === 0) return res.status(404).json({ error: 'not_found' })
  res.status(204).end()
})
EOF_FILE

cat > src/routes/attachments.ts <<'EOF_FILE'
import { Router } from 'express'
import { db } from '../db.ts'
import { requireUser } from '../middleware/auth.ts'
import { requireMember } from '../middleware/membership.ts'
import { signedUrl } from '../storage.ts'

export const attachments = Router()

attachments.get('/projects/:projectId/attachments/:attachmentId', requireUser, requireMember, async (req, res) => {
  const row = await db.oneOrNone<{ storage_key: string }>(
    `SELECT a.storage_key FROM attachments a JOIN tasks t ON t.id = a.task_id
      WHERE a.id = $1 AND t.project_id = $2`,
    [req.params.attachmentId, req.params.projectId],
  )
  if (!row) return res.status(404).json({ error: 'not_found' })
  res.redirect(302, await signedUrl(row.storage_key, 300))
})
EOF_FILE

cat > src/storage.ts <<'EOF_FILE'
export async function signedUrl(key: string, seconds: number): Promise<string> {
  const base = process.env.STORAGE_URL ?? 'https://files.example.invalid'
  return `${base}/${encodeURIComponent(key)}?expires=${Math.floor(Date.now() / 1000) + seconds}`
}
EOF_FILE

cat > src/server.ts <<'EOF_FILE'
import cookieParser from 'cookie-parser'
import express from 'express'
import { attachments } from './routes/attachments.ts'
import { comments } from './routes/comments.ts'
import { projects } from './routes/projects.ts'
import { tasks } from './routes/tasks.ts'

const app = express()
app.use(express.json({ limit: '100kb' }), cookieParser())
app.use(projects, tasks, comments, attachments)
app.use((err: unknown, _req: express.Request, res: express.Response, _next: express.NextFunction) => {
  res.status(400).json({ error: 'bad_request' })
})
app.listen(Number(process.env.PORT ?? 3000))
EOF_FILE

cat > migrations/0001_init.sql <<'EOF_FILE'
CREATE TABLE projects (id uuid PRIMARY KEY DEFAULT uuidv7(), name text NOT NULL);
CREATE TABLE project_members (
  project_id uuid NOT NULL REFERENCES projects (id),
  user_id uuid NOT NULL,
  role text NOT NULL CHECK (role IN ('owner', 'member')),
  PRIMARY KEY (project_id, user_id)
);
CREATE TABLE tasks (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  project_id uuid NOT NULL REFERENCES projects (id),
  title text NOT NULL,
  status text NOT NULL DEFAULT 'open',
  due_at timestamptz,
  created_by uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE comments (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  task_id uuid NOT NULL REFERENCES tasks (id),
  author_id uuid NOT NULL,
  body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE attachments (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  task_id uuid NOT NULL REFERENCES tasks (id),
  storage_key text NOT NULL
);
CREATE TABLE sessions (
  token_hash bytea PRIMARY KEY,
  user_id uuid NOT NULL,
  expires_at timestamptz NOT NULL
);
EOF_FILE

git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Tasks API'
