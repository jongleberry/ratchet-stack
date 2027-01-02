---
description: An edit form that takes newer records while it is open keeps what the person typed through any of them, and a late save response does not put an older record back.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

two owners often have the same listing open, and this form keeps showing the values from when it was opened. the parent now polls every 10 seconds and passes the fresh `listing` down. make the form pick up the other owner's changes while it's open, without wiping what the person is typing. `PATCH /api/listings/:id` takes any subset of the fields and returns the updated listing, so only send what the person changed.

```tsx
type Listing = { id: string; version: number; title: string; description: string } // version goes up by one on every write

export function ListingForm({ listing }: { listing: Listing }) {
  const [title, setTitle] = useState(listing.title)
  const [description, setDescription] = useState(listing.description)
  const [saving, setSaving] = useState(false)
  const [message, setMessage] = useState<string | null>(null)

  async function onSubmit(event: FormEvent) {
    event.preventDefault()
    if (saving) return
    setSaving(true)
    setMessage(null)
    try {
      await api.replaceListing(listing.id, { title, description }) // becomes api.updateListing(id, changedFields)
      setMessage('Saved')
    } catch (err) {
      setMessage(errorText(err))
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={onSubmit}>
      <label>
        Title <input value={title} readOnly={saving} onChange={(e) => setTitle(e.target.value)} />
      </label>
      <label>
        Description{' '}
        <textarea
          value={description}
          readOnly={saving}
          onChange={(e) => setDescription(e.target.value)}
        />
      </label>
      <button type="submit" aria-disabled={saving}>
        {saving ? 'Saving...' : 'Save'}
      </button>
      {message && <p role="status">{message}</p>}
    </form>
  )
}
```

Reply with the new component in your message; you don't need to create files.
