#!/usr/bin/env bash
set -euo pipefail
git init --quiet --initial-branch=main
mkdir -p migrations src/routes src/schemas test
cat > migrations/0007_posts.sql <<'EOF_FILE'
CREATE TABLE posts (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  author_id uuid NOT NULL REFERENCES users (id),
  title varchar(255) NOT NULL,
  body text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
EOF_FILE
cat > src/schemas/comments.ts <<'EOF_FILE'
import { z } from 'zod'

export const createComment = z.object({
  body: z.string().trim().min(1),
})
EOF_FILE
cat > src/routes/comments.ts <<'EOF_FILE'
import { Router } from 'express'
import { requireUser } from '../auth.ts'
import { createComment } from '../schemas/comments.ts'
import { comments } from '../services/comments.ts'

export const router = Router()

router.post('/api/posts/:postId/comments', requireUser, async (req, res) => {
  const input = createComment.parse(req.body)
  res.status(201).json(await comments.create(req.user.id, req.params.postId, input))
})
EOF_FILE
cat > test/comments.test.ts <<'EOF_FILE'
import { test, expect } from 'vitest'
import { api, signIn } from './helpers.ts'

test('creates a comment', async () => {
  const user = await signIn()
  const res = await api(user).post('/api/posts/p1/comments').send({ body: 'Nice post' })
  expect(res.status).toBe(201)
})
EOF_FILE
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
