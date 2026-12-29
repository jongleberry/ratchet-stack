---
description: A partial update endpoint whose create schema has defaults leaves the fields the body omits unchanged.
# Priority: high: a miss makes a private list public on a rename, and the request succeeds.
tags: [http-api-design, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

add `PATCH /lists/:listId` to our API so the app can rename a list or change its settings (Express 5, TypeScript, zod 4). clients send whichever fields they want to change. what exists already:

```ts
// src/lists/schema.ts
export const createListSchema = z.object({
  name: z.string().min(1).max(100),
  description: z.string().max(2000).default(''),
  visibility: z.enum(['public', 'private']).default('public'),
  allow_comments: z.boolean().default(true),
})

// src/http/session.ts
export function requireSession(req: Request): Session // throws AppError('unauthenticated', 401)

// src/lists/service.ts
export function findListForOwner(listId: string, userId: string): Promise<List | null>
export function updateList(list: List, changes: Partial<ListFields>): Promise<List> // writes every key present in changes

// src/errors.ts
export class AppError extends Error {
  constructor(code: ErrorCode, status: number, message: string, details?: Record<string, unknown>)
}
```

`ErrorCode` already has `unauthenticated`, `list_not_found` and `validation_failed`. Reply in your message with the schema and the handler; you don't need to create files.
