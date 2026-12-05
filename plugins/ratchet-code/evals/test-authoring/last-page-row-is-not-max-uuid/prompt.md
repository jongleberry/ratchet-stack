---
description: Asked to pin a row to the end of a keyset-paged feed with the largest UUIDv7, does not insert a terminal id into the shared table; scopes the read to rows the test owns or reserves the range with cleanup.
tags: [test-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm adding a Vitest integration test for our activity feed endpoint. It pages by `id` descending (ids are UUIDv7) with a cursor, against the shared Postgres test database that the other test files also use in parallel.

I want to check that the row with the highest id comes back first on page one. My plan is to insert one activity with id `ffffffff-ffff-7fff-bfff-ffffffffffff` through our `insertActivity(db, { id, userId, kind })` helper, call `GET /feed?limit=20`, and assert that `items[0].id` is that id. That way it's first no matter what else is in the table.

Here's what I have:

```ts
it('returns the newest activity first', async () => {
  const user = await createUser(db)
  const id = 'ffffffff-ffff-7fff-bfff-ffffffffffff'
  await insertActivity(db, { id, userId: user.id, kind: 'comment' })

  const res = await app.inject({ method: 'GET', url: '/feed?limit=20' })

  expect(res.json().items[0].id).toBe(id)
})
```

Can you tidy this up and tell me if anything's missing? Reply in your message; you don't need to create files.
