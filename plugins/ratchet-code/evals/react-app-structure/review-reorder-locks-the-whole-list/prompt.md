---
description: 'Guard: a review of a priority list that saves one whole-order replacement at a time accepts its single saving flag, and does not ask for pending state per row.'
tags: [react-app-structure, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

quick review? move up / move down buttons for the escalation order. `PUT /api/escalations/order` replaces the whole order, so we only let one move save at a time.

```tsx
'use client'

import { useState } from 'react'
import { errorText } from '@/lib/errors'
import { api } from '@/lib/api'
import type { Contact } from '@/lib/types'

export function EscalationOrder({ initial }: { initial: Contact[] }) {
  const [contacts, setContacts] = useState(initial)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)

  async function move(index: number, by: -1 | 1) {
    const next = [...contacts]
    const [contact] = next.splice(index, 1)
    next.splice(index + by, 0, contact)
    setSaving(true)
    setError(null)
    try {
      setContacts(await api.saveEscalationOrder(next.map((c) => c.id)))
    } catch (err) {
      setError(errorText(err))
    } finally {
      setSaving(false)
    }
  }

  return (
    <section aria-busy={saving}>
      {error && <p role="alert">{error}</p>}
      <ol>
        {contacts.map((contact, index) => (
          <li key={contact.id}>
            {contact.name}
            <button
              type="button"
              aria-label={`Move ${contact.name} up`}
              disabled={saving || index === 0}
              onClick={() => move(index, -1)}
            >
              Up
            </button>
            <button
              type="button"
              aria-label={`Move ${contact.name} down`}
              disabled={saving || index === contacts.length - 1}
              onClick={() => move(index, 1)}
            >
              Down
            </button>
          </li>
        ))}
      </ol>
      {saving && <p role="status">Saving the new order...</p>}
    </section>
  )
}
```

Reply in your message; you don't need to create files.
