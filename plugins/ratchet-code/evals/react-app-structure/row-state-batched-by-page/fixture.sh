#!/usr/bin/env bash
# Builds a small Next.js feed on main, then a branch that shows which posts the viewer has saved.
set -euo pipefail

git init --quiet --initial-branch=main
git config user.name eval
git config user.email eval@example.invalid

mkdir -p app/feed components lib
cat > package.json <<'EOF2'
{
  "name": "reader",
  "private": true,
  "dependencies": {
    "next": "^16.0.0",
    "react": "^19.2.0",
    "react-dom": "^19.2.0"
  }
}
EOF2
cat > lib/types.ts <<'EOF2'
export type Post = { id: string; title: string; excerpt: string }
export type FeedPage = { posts: Post[]; nextCursor: string | null }
EOF2
cat > app/feed/page.tsx <<'EOF2'
import { Feed } from '@/components/feed'
import type { FeedPage } from '@/lib/types'

export default async function FeedPage() {
  const first: FeedPage = await fetch(`${process.env.API_ORIGIN}/api/feed`, {
    cache: 'no-store',
  }).then((r) => r.json())
  return <Feed initial={first} />
}
EOF2
cat > components/feed.tsx <<'EOF2'
'use client'

import { useState } from 'react'
import type { FeedPage, Post } from '@/lib/types'
import { PostRow } from './post-row'

export function Feed({ initial }: { initial: FeedPage }) {
  const [posts, setPosts] = useState<Post[]>(initial.posts)
  const [cursor, setCursor] = useState(initial.nextCursor)

  async function loadMore() {
    if (!cursor) return
    const page: FeedPage = await fetch(`/api/feed?cursor=${cursor}`).then((r) => r.json())
    setPosts((prev) => [...prev, ...page.posts])
    setCursor(page.nextCursor)
  }

  return (
    <section>
      {posts.map((post) => (
        <PostRow key={post.id} post={post} />
      ))}
      {cursor && <button onClick={loadMore}>Load more</button>}
    </section>
  )
}
EOF2
cat > components/post-row.tsx <<'EOF2'
import type { Post } from '@/lib/types'

export function PostRow({ post }: { post: Post }) {
  return (
    <article>
      <h2>{post.title}</h2>
      <p>{post.excerpt}</p>
    </article>
  )
}
EOF2
git add --all
git commit --quiet --message 'Initial commit'

git checkout --quiet -b saved-posts
cat > lib/types.ts <<'EOF2'
export type Post = { id: string; title: string; excerpt: string }
export type FeedPage = { posts: Post[]; nextCursor: string | null }
/** GET /api/saved?ids=… answers with the ids, among those asked about, that the viewer saved. */
export type SavedResponse = { saved: string[] }
EOF2
cat > components/feed.tsx <<'EOF2'
'use client'

import { useEffect, useState } from 'react'
import type { FeedPage, Post, SavedResponse } from '@/lib/types'
import { PostRow } from './post-row'

export function Feed({ initial }: { initial: FeedPage }) {
  const [posts, setPosts] = useState<Post[]>(initial.posts)
  const [cursor, setCursor] = useState(initial.nextCursor)
  const [saved, setSaved] = useState<Record<string, boolean> | null>(null)

  useEffect(() => {
    const ids = initial.posts.map((p) => p.id).join(',')
    fetch(`/api/saved?ids=${ids}`)
      .then((r) => r.json())
      .then((body: SavedResponse) => {
        setSaved(Object.fromEntries(body.saved.map((id) => [id, true])))
      })
  }, [initial])

  async function loadMore() {
    if (!cursor) return
    const page: FeedPage = await fetch(`/api/feed?cursor=${cursor}`).then((r) => r.json())
    setPosts((prev) => [...prev, ...page.posts])
    setCursor(page.nextCursor)
  }

  return (
    <section>
      {posts.map((post) => (
        <PostRow
          key={post.id}
          post={post}
          batchLoaded={saved !== null}
          saved={saved?.[post.id]}
        />
      ))}
      {cursor && <button onClick={loadMore}>Load more</button>}
    </section>
  )
}
EOF2
cat > components/post-row.tsx <<'EOF2'
'use client'

import { useEffect, useState } from 'react'
import type { Post } from '@/lib/types'

/**
 * `batchLoaded` is true once the feed's `/api/saved` answer is in. `saved` is undefined when that
 * answer says nothing about this post.
 */
export function PostRow({
  post,
  batchLoaded,
  saved,
}: {
  post: Post
  batchLoaded: boolean
  saved: boolean | undefined
}) {
  const [isSaved, setIsSaved] = useState(saved)

  useEffect(() => {
    if (!batchLoaded) return
    if (saved !== undefined) {
      setIsSaved(saved)
      return
    }
    fetch(`/api/posts/${post.id}/saved`)
      .then((r) => r.json())
      .then((body: { saved: boolean }) => setIsSaved(body.saved))
  }, [post.id, batchLoaded, saved])

  return (
    <article>
      <h2>{post.title}</h2>
      <p>{post.excerpt}</p>
      <button aria-pressed={isSaved === true} disabled={isSaved === undefined}>
        {isSaved ? 'Saved' : 'Save'}
      </button>
    </article>
  )
}
EOF2
git add --all
git commit --quiet --message 'Show whether the viewer saved each post in the feed'
git checkout --quiet main
