import { randomBytes } from 'node:crypto'

// Opaque id stored in the session cookie.
export function newSessionId(): string {
  return randomBytes(8).toString('hex')
}
