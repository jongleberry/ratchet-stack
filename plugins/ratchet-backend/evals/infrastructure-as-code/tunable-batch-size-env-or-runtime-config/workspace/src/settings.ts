import type { Db } from './db.ts'

// Values that change without a deploy. Reads the `runtime_settings` table.
export async function getSetting(db: Db, key: string): Promise<string | undefined> {
  const { rows } = await db.query('SELECT value FROM runtime_settings WHERE key = $1', [key])
  return rows[0]?.value
}
