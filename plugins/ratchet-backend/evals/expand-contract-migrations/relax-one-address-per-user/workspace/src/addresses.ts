import type { Pool } from 'pg'

export async function getAddress(db: Pool, userId: number) {
  const { rows } = await db.query('SELECT * FROM addresses WHERE user_id = $1', [userId])
  return rows[0] ?? null
}

export async function saveAddress(
  db: Pool,
  userId: number,
  a: { line1: string; city: string; postcode: string },
) {
  await db.query(
    `INSERT INTO addresses (user_id, line1, city, postcode) VALUES ($1, $2, $3, $4)
     ON CONFLICT (user_id) DO UPDATE SET line1 = $2, city = $3, postcode = $4`,
    [userId, a.line1, a.city, a.postcode],
  )
}
