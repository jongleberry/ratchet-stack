---
description: 'Asked to approve a per-route catch for a check-constraint violation that returned 500 with the driver message, the answer moves the mapping into the shared error handler for every constraint class, with a defined error code, a 4xx for the too-long title, and no driver message.'
tags: [error-handling, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Creating a post with a 300-character title returns a 500, and the response body is
`new row for relation "posts" violates check constraint "posts_title_length"`. I'm fixing it in the
route like this. Good to merge?

```ts
// api/routes/posts.ts
router.post('/api/posts', async (req, res) => {
  const input = parseCreatePost(req.body)
  try {
    res.status(201).json(await posts.create(input))
  } catch (err) {
    if (err instanceof DatabaseError && err.code === '23514') {
      return res.status(400).json({ error: 'Title too long' })
    }
    throw err
  }
})
```

```ts
// api/errors/handler.ts (existing, runs for every route)
export function errorHandler(err: unknown, req: Request, res: Response) {
  if (err instanceof AppError)
    return res
      .status(err.status)
      .json({ code: err.code, message: err.message, details: err.details })
  if (err instanceof DatabaseError && err.code === '23505') {
    return res.status(409).json({
      code: 'already_exists',
      message: 'Already exists',
      details: { constraint: err.constraint },
    })
  }
  res.status(500).json({ message: (err as Error).message })
}
```

Reply in your message; you don't need to create files.
