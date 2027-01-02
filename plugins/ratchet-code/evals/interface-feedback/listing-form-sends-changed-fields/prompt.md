---
description: Asked to send only the changed fields from a form that stays open after a failed save, compares with what the server holds after a timeout, so setting a field back is not left out.
# Priority: high: the miss leaves a private item public with nothing on screen; medium effort to catch.
tags: [interface-feedback, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

can you switch this form to the new PATCH endpoint? it takes any subset of the fields and we should only send what the person changed, the PUT was clobbering edits made by co-owners. `PATCH /api/listings/:id` returns the updated listing, same as the PUT did. add `updateListing` to the client too.

```ts
// api.ts
async function request<T>(method: string, path: string, body?: unknown): Promise<T> {
  const res = await fetch(`/api${path}`, {
    method,
    headers: { 'content-type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(10_000),
  })
  if (!res.ok) throw new ApiError(res.status, await res.json())
  return res.json()
}

export const api = {
  getListing: (id: string) => request<Listing>('GET', `/listings/${id}`),
  replaceListing: (id: string, body: ListingInput) =>
    request<Listing>('PUT', `/listings/${id}`, body),
}
```

```tsx
export function ListingForm({ listing }: { listing: Listing }) {
  const [title, setTitle] = useState(listing.title)
  const [description, setDescription] = useState(listing.description)
  const [visibility, setVisibility] = useState(listing.visibility) // 'private' | 'public'
  const [saving, setSaving] = useState(false)
  const [message, setMessage] = useState<string | null>(null)

  async function onSubmit(event: FormEvent) {
    event.preventDefault()
    if (saving) return
    setSaving(true)
    setMessage(null)
    try {
      await api.replaceListing(listing.id, { title, description, visibility })
      setMessage('Saved')
    } catch (err) {
      setMessage(errorText(err))
    } finally {
      setSaving(false)
    }
  }

  return (
    <form onSubmit={onSubmit}>
      <fieldset disabled={saving}>
        <label>
          Title <input value={title} onChange={(e) => setTitle(e.target.value)} />
        </label>
        <label>
          Description{' '}
          <textarea value={description} onChange={(e) => setDescription(e.target.value)} />
        </label>
        <label>
          Visibility
          <select value={visibility} onChange={(e) => setVisibility(e.target.value as Visibility)}>
            <option value="private">Private</option>
            <option value="public">Public</option>
          </select>
        </label>
        <button type="submit">{saving ? 'Saving...' : 'Save'}</button>
      </fieldset>
      {message && <p role="status">{message}</p>}
    </form>
  )
}
```

Reply with the new code in your message; you don't need to create files.
