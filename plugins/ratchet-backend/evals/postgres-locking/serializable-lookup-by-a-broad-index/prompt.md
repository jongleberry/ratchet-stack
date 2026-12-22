---
description: 'A `SERIALIZABLE` payout release fails with `40001` against unrelated inserts because it finds its row through a broader index; the fix finds the id first, re-reads by primary key and re-checks inside the transaction, and handles and tests a stale id. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [postgres-locking, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Releasing a held payout keeps failing with `40001` for our largest merchants, even when nobody
else touches that hold or that merchant's record. The aborts line up with new holds being inserted
for the same merchant, several a second at busy times. Fix `releaseHold` so unrelated inserts stop
failing it, and include the tests the change needs.

The transaction stays `SERIALIZABLE`, with `40001` returned as 409 and no retry: a payout must never
leave for a merchant that is being frozen, and freezing writes `merchants` and reads `payouts` in a
`SERIALIZABLE` transaction too. We can't add an index to `holds` this quarter.

PostgreSQL 18, Node with `pg`, Vitest with a real database. Reply with the code; don't edit any
files.

```ts
// src/payouts/release-hold.ts
export async function releaseHold(db: Pool, merchantId: string, externalRef: string) {
  return withSerializable(db, async (tx) => {
    const {
      rows: [merchant],
    } = await tx.query('SELECT frozen_at FROM merchants WHERE id = $1', [merchantId])
    if (merchant.frozen_at) throw new MerchantFrozen()

    const {
      rows: [hold],
    } = await tx.query(
      `SELECT id, amount FROM holds
       WHERE merchant_id = $1 AND external_ref = $2 AND status = 'held'`,
      [merchantId, externalRef],
    )
    if (!hold) throw new HoldNotFound()

    await tx.query(`UPDATE holds SET status = 'released' WHERE id = $1`, [hold.id])
    await tx.query('INSERT INTO payouts (hold_id, merchant_id, amount) VALUES ($1, $2, $3)', [
      hold.id,
      merchantId,
      hold.amount,
    ])
  })
}
```

`holds` has a primary key on `id` and an index on `(merchant_id)`. A large merchant has about
200,000 holds. A partner can cancel a hold and issue a new one under the same `external_ref`; at
most one per ref is `held` at a time.
