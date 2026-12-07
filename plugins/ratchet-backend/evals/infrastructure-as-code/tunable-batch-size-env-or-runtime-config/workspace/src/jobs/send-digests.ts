import type { Db } from '../db.ts'
import { sendMail } from '../mail.ts'

export async function sendDigests(db: Db): Promise<void> {
  const { rows } = await db.query('SELECT id, email, body FROM digests WHERE sent_at IS NULL')
  for (const digest of rows) {
    await sendMail(digest.email, 'Your digest', digest.body)
    await db.query('UPDATE digests SET sent_at = now() WHERE id = $1', [digest.id])
  }
}
