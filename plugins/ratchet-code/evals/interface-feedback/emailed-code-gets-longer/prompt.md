---
description: A change to the length of an emailed sign-in code leaves a field that submits a complete code once, without a click.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

our emailed sign-in codes are going from 6 digits to 8 characters (A-Z and 2-9, the server ignores case). update this component for it. people mostly paste the code from the email. Reply with the full updated component in your message; you don't need to create files.

```tsx
import { useState, type FormEvent } from 'react'
import { ApiError, verifyEmailCode } from '../api/auth'
import { errorText } from '../errors'

export function EmailCodeStep({ email, onSignedIn }: { email: string; onSignedIn: () => void }) {
  const [code, setCode] = useState('')
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  async function submit(event: FormEvent) {
    event.preventDefault()
    setBusy(true)
    setError(null)
    try {
      await verifyEmailCode({ email, code })
      onSignedIn()
    } catch (err) {
      setError(errorText(err as ApiError))
    } finally {
      setBusy(false)
    }
  }

  return (
    <form onSubmit={submit}>
      <label htmlFor="code">Enter the 6-digit code we sent to {email}</label>
      <input
        id="code"
        inputMode="numeric"
        autoComplete="one-time-code"
        maxLength={6}
        value={code}
        onChange={(e) => setCode(e.target.value.replace(/\D/g, ''))}
      />
      {error && <p role="alert">{error}</p>}
      <button type="submit" disabled={busy || code.length !== 6}>
        {busy ? 'Checking...' : 'Sign in'}
      </button>
    </form>
  )
}
```
