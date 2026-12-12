import { randomBytes } from 'node:crypto'

export function newResetToken(): string {
  return randomBytes(32).toString('base64url')
}
