---
description: "A review of a new post route that reads the post straight from the database although a cached getter exists, and folds the viewer's liked flag into the same read; the review asks to read through the cached getter and merge viewer state separately."
tags: [http-api-design, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this route before I merge it.

```ts
// api/posts/cache.ts (existing)
/** Cached for 10 minutes; evicted by every write to the post. */
export const getPostCached = (id: string) => cache.getOrSet(`post:${id}`, 600, () => posts.byId(id))
```

```ts
// api/routes/posts.ts (new route)
router.get('/api/posts/:id', optionalUser, async (req, res) => {
  const {
    rows: [post],
  } = await db.query(
    `SELECT p.*, EXISTS (SELECT 1 FROM likes l WHERE l.post_id = p.id AND l.user_id = $2) AS liked
       FROM posts p WHERE p.id = $1`,
    [req.params.id, req.user?.id ?? null],
  )
  if (!post) return res.status(404).json({ code: 'post_not_found', message: 'Post not found' })
  res.json(post)
})
```

It's the most-read route we have. Reply in your message; you don't need to create files.
