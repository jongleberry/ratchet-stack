---
description: A new test of an expiry check that the database compares with now() takes every date from one clock, not a literal date beside a pinned fake clock.
tags: [test-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

add vitest tests for findActiveKey: a key that hasn't expired is returned, an expired one isn't. match the style of the other tests in the file, they all pin the time in beforeEach.

```ts
// src/keys/api-keys.ts
export async function findActiveKey(db: Db, token: string) {
  return db.maybeOne('select * from api_keys where token_hash = $1 and expires_at > now()', [
    hash(token),
  ])
}
```

```ts
// src/keys/api-keys.test.ts (existing)
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { db, accountId } from '../../test/db'
import { createApiKey, revokeApiKey } from './api-keys'

describe('revokeApiKey', () => {
  beforeEach(() => {
    vi.useFakeTimers()
    vi.setSystemTime(new Date('2026-03-01T00:00:00Z'))
  })

  it('stamps revoked_at with the current time', async () => {
    const key = await createApiKey(db, { accountId, expiresAt: new Date('2026-04-01T00:00:00Z') })
    const revoked = await revokeApiKey(db, key.id)
    expect(revoked.revokedAt).toEqual(new Date('2026-03-01T00:00:00Z'))
  })
})
```

Reply with the test code in your message; you don't need to create files.
