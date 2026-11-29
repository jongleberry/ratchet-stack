import type { Pool } from 'pg'
import { cityOfUser, withShippingAddress } from './sql/fragments'

export async function listShippableOrders(db: Pool) {
  const { rows } = await db.query(
    `SELECT o.id, o.total, ship.line1, ship.city, ship.postcode
       FROM orders o
       JOIN users u ON u.id = o.user_id
       ${withShippingAddress}
      WHERE o.status = 'paid'
      ORDER BY o.id`,
  )
  return rows
}

export async function ordersByCity(db: Pool) {
  const { rows } = await db.query(
    `SELECT ${cityOfUser} AS city, count(*) AS orders
       FROM orders o
       JOIN users u ON u.id = o.user_id
      GROUP BY 1`,
  )
  return rows
}

export async function cityForUser(db: Pool, userId: number) {
  const { rows } = await db.query('SELECT city FROM addresses WHERE user_id = $1 LIMIT 1', [userId])
  return rows[0]?.city ?? null
}
