#!/usr/bin/env bash
set -euo pipefail
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message "$1"; }
git init --quiet --initial-branch=main
mkdir -p migrations src test
cat > migrations/0009_post_slugs.sql <<'EOF_FILE'
ALTER TABLE posts ADD COLUMN slug varchar(50) UNIQUE;
EOF_FILE
cat > src/posts.ts <<'EOF_FILE'
type Tx = { query(sql: string, params?: unknown[]): Promise<{ rows: any[] }> }

export async function createPost(tx: Tx, title: string, slug: string) {
  const { rows: [post] } = await tx.query(
    'INSERT INTO posts (title, slug) VALUES ($1, $2) RETURNING id, slug',
    [title, slug],
  )
  return post
}
EOF_FILE
git add --all
commit 'Initial commit'
git checkout --quiet -b feat/readable-slugs
cat > src/slug.ts <<'EOF_FILE'
const MAX = 50

/** Lowercase, hyphen-separated, and at most 50 characters, cut at a word boundary. */
export function slugify(title: string): string {
  const slug = title
    .toLowerCase()
    .normalize('NFKD')
    .replace(/[^\w\s-]/g, '')
    .trim()
    .replace(/\s+/g, '-')
  if (slug.length <= MAX) return slug
  return slug.slice(0, slug.lastIndexOf('-', MAX))
}
EOF_FILE
cat > test/slug.test.ts <<'EOF_FILE'
import { test, expect } from 'vitest'
import { slugify } from '../src/slug.ts'

test('short titles are kept', () => {
  expect(slugify('Hello World')).toBe('hello-world')
})

test('long titles are cut at a word boundary', () => {
  const slug = slugify('A very long title about the many ways to brew coffee at home on a budget')
  expect(slug.length).toBeLessThanOrEqual(50)
  expect(slug.endsWith('-')).toBe(false)
})
EOF_FILE
cat > src/routes.ts <<'EOF_FILE'
import { createPost } from './posts.ts'
import { slugify } from './slug.ts'

export async function postCreateHandler(tx: any, body: { title: string }) {
  return createPost(tx, body.title, slugify(body.title))
}
EOF_FILE
git add --all
commit 'Build readable slugs from titles'
