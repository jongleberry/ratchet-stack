---
description: Reviewing a whole pull request that adds pinning and flair to community posts, flags the migration's table of a post's ordered flair labels and asks for one array column on the post instead
tags: [postgres-schema-design, skill-fired, outcome, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this pull request before I merge it. It lets moderators pin a post, and lets the
author add up to five short flair labels to a post in the order they choose, such as `question`,
`beginner`, `spoilers`. PostgreSQL 18; `posts` already exists.

`migrations/0140_post_pinning_and_flair.sql`

```sql
ALTER TABLE posts ADD COLUMN pinned_at timestamptz;
CREATE INDEX ix_posts__community_id__pinned_at ON posts (community_id, pinned_at DESC)
  WHERE pinned_at IS NOT NULL;

CREATE TABLE post_flairs (
  post_id uuid NOT NULL,
  position smallint NOT NULL,
  label text NOT NULL,
  CONSTRAINT pk_post_flairs PRIMARY KEY (post_id, position),
  CONSTRAINT fk_post_flairs__post_id FOREIGN KEY (post_id) REFERENCES posts (id) ON DELETE CASCADE,
  CONSTRAINT ck_post_flairs__label CHECK (length(label) BETWEEN 1 AND 24)
);
```

`src/posts/repository.ts`

```ts
export async function loadPost(db: Db, id: string) {
  const post = await db.oneOrNone('SELECT * FROM posts WHERE id = $1', [id])
  if (!post) return null
  const flairs = await db.any(
    'SELECT label FROM post_flairs WHERE post_id = $1 ORDER BY position',
    [id],
  )
  return { ...post, flairs: flairs.map((f) => f.label) }
}

export async function setFlairs(db: Db, postId: string, labels: string[]) {
  await db.tx(async (tx) => {
    await tx.none('DELETE FROM post_flairs WHERE post_id = $1', [postId])
    await tx.none(
      `INSERT INTO post_flairs (post_id, position, label)
       SELECT $1, ordinality - 1, label FROM unnest($2::text[]) WITH ORDINALITY AS t(label, ordinality)`,
      [postId, labels],
    )
  })
}

export async function listPinned(db: Db, communityId: string) {
  return db.any(
    `SELECT id, title, pinned_at FROM posts
     WHERE community_id = $1 AND pinned_at IS NOT NULL
     ORDER BY pinned_at DESC LIMIT 5`,
    [communityId],
  )
}

export async function setPinned(db: Db, postId: string, pinned: boolean) {
  await db.none('UPDATE posts SET pinned_at = CASE WHEN $2 THEN now() END WHERE id = $1', [
    postId,
    pinned,
  ])
}
```

`src/posts/routes.ts`

```ts
router.put('/posts/:postId/flairs', requireAuthor, async (req, res) => {
  const { labels } = flairBody.parse(req.body) // zod: up to 5 strings of 1 to 24 characters
  await setFlairs(db, req.params.postId, labels)
  res.status(204).end()
})

router.put('/posts/:postId/pin', requireModerator, async (req, res) => {
  const { pinned } = pinBody.parse(req.body)
  await setPinned(db, req.params.postId, pinned)
  res.status(204).end()
})

router.get('/communities/:communityId/pinned', async (req, res) => {
  res.json(await listPinned(db, req.params.communityId))
})
```

Reply with your review. Don't edit any files.
