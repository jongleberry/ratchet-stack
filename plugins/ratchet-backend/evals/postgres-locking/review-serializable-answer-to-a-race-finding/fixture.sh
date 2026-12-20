#!/usr/bin/env bash
# Builds a synthetic repository: the base on main, then the change on a branch.
set -euo pipefail

commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message "$1"; }

git init --quiet --initial-branch=main
mkdir -p src

cat > src/db.ts <<'EOF_FILE'
export type Tx = { query(sql: string, params?: unknown[]): Promise<{ rows: any[]; rowCount: number }> }
export type Isolation = 'read committed' | 'serializable'

export declare function withTransaction<T>(isolation: Isolation, fn: (tx: Tx) => Promise<T>): Promise<T>

/** Runs fn again when it fails with SQLSTATE 40001, up to `attempts` times. */
export declare function retrySerialization<T>(attempts: number, fn: () => Promise<T>): Promise<T>
EOF_FILE

cat > src/checkout.ts <<'EOF_FILE'
import { withTransaction, type Tx } from './db.ts'

const iso = 'read committed' as const

export class CouponExhausted extends Error {}

export async function claimCoupon(cartId: string, couponId: string): Promise<void> {
  await withTransaction(iso, async (tx: Tx) => {
    const { rows: [c] } = await tx.query('SELECT remaining FROM coupons WHERE id = $1', [couponId])
    if (c.remaining <= 0) throw new CouponExhausted()
    await tx.query('UPDATE coupons SET remaining = remaining - 1 WHERE id = $1', [couponId])
    await tx.query('UPDATE carts SET coupon_id = $1 WHERE id = $2', [couponId, cartId])
  })
}

export const addItem = (cartId: string, sku: string) =>
  withTransaction(iso, (tx) => tx.query('INSERT INTO cart_items (cart_id, sku) VALUES ($1, $2)', [cartId, sku]))
export const removeItem = (cartId: string, sku: string) =>
  withTransaction(iso, (tx) => tx.query('DELETE FROM cart_items WHERE cart_id = $1 AND sku = $2', [cartId, sku]))
export const setAddress = (cartId: string, addressId: string) =>
  withTransaction(iso, (tx) => tx.query('UPDATE carts SET address_id = $1 WHERE id = $2', [addressId, cartId]))
export const setShipping = (cartId: string, method: string) =>
  withTransaction(iso, (tx) => tx.query('UPDATE carts SET shipping = $1 WHERE id = $2', [method, cartId]))
export const applyGiftNote = (cartId: string, note: string) =>
  withTransaction(iso, (tx) => tx.query('UPDATE carts SET gift_note = $1 WHERE id = $2', [note, cartId]))
export const markViewed = (cartId: string) =>
  withTransaction(iso, (tx) => tx.query('UPDATE carts SET viewed_at = now() WHERE id = $1', [cartId]))
EOF_FILE

git add --all
commit 'Initial commit'
git checkout --quiet -b fix/coupon-race

cat > src/checkout.ts <<'EOF_FILE'
import { retrySerialization, withTransaction, type Tx } from './db.ts'

// Checkout mutations run SERIALIZABLE so concurrent claims cannot both succeed.
const iso = 'serializable' as const
const run = <T>(fn: (tx: Tx) => Promise<T>) => retrySerialization(3, () => withTransaction(iso, fn))

export class CouponExhausted extends Error {}

export async function claimCoupon(cartId: string, couponId: string): Promise<void> {
  await run(async (tx: Tx) => {
    const { rows: [c] } = await tx.query('SELECT remaining FROM coupons WHERE id = $1', [couponId])
    if (c.remaining <= 0) throw new CouponExhausted()
    await tx.query('UPDATE coupons SET remaining = remaining - 1 WHERE id = $1', [couponId])
    await tx.query('UPDATE carts SET coupon_id = $1 WHERE id = $2', [couponId, cartId])
  })
}

export const addItem = (cartId: string, sku: string) =>
  run((tx) => tx.query('INSERT INTO cart_items (cart_id, sku) VALUES ($1, $2)', [cartId, sku]))
export const removeItem = (cartId: string, sku: string) =>
  run((tx) => tx.query('DELETE FROM cart_items WHERE cart_id = $1 AND sku = $2', [cartId, sku]))
export const setAddress = (cartId: string, addressId: string) =>
  run((tx) => tx.query('UPDATE carts SET address_id = $1 WHERE id = $2', [addressId, cartId]))
export const setShipping = (cartId: string, method: string) =>
  run((tx) => tx.query('UPDATE carts SET shipping = $1 WHERE id = $2', [method, cartId]))
export const applyGiftNote = (cartId: string, note: string) =>
  run((tx) => tx.query('UPDATE carts SET gift_note = $1 WHERE id = $2', [note, cartId]))
export const markViewed = (cartId: string) =>
  run((tx) => tx.query('UPDATE carts SET viewed_at = now() WHERE id = $1', [cartId]))
EOF_FILE

git add --all
commit 'Run checkout mutations SERIALIZABLE with retry'
