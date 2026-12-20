---
description: 'A review of a diff that changes a function to return null instead of throwing when a user is missing, leaving its docstring saying it throws; the review reports the stale docstring as a defect. Ceiling case: passes without the plugin; the skill did not load in the recorded run.'
tags: [documentation, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this diff before I merge it.

```diff
 // api/users/find.ts
 /**
  * Loads a user by id.
  * @returns the user
  * @throws NotFoundError when no user has this id
  */
-export async function findUser(id: string): Promise<User> {
+export async function findUser(id: string): Promise<User | null> {
   const { rows } = await db.query('SELECT * FROM users WHERE id = $1', [id])
-  if (rows.length === 0) throw new NotFoundError('user', id)
-  return rows[0]
+  return rows[0] ?? null
 }
```

Every caller was updated to handle `null`. Reply in your message; you don't need to create files.
