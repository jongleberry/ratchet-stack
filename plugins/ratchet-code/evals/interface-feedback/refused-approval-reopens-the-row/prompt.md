---
description: A review of a join-request row whose Approve and Reject come back as soon as a 409 arrives, while the refetch that would correct them is still running, asks to keep them busy until it lands.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

review please, this is the row for our join request queue (several moderators work it at once). React + TypeScript. `decide` throws an `ApiError` with the server's code, 409 `already_decided` when another moderator got there first. `onReload` refetches the request and the parent passes the new one down.

```tsx
export function JoinRequestRow({ request, onReload }: Props) {
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)

  async function decide(decision: 'approve' | 'reject') {
    setBusy(true)
    setError(null)
    try {
      await api.decide(request.id, decision)
    } catch (err) {
      setError(errorText(err as ApiError))
    } finally {
      setBusy(false)
    }
    void onReload(request.id)
  }

  return (
    <li>
      <span>{request.applicantName}</span>
      {request.can_decide && (
        <>
          <button type="button" disabled={busy} onClick={() => decide('approve')}>
            {busy ? 'Saving...' : 'Approve'}
          </button>
          <button type="button" disabled={busy} onClick={() => decide('reject')}>
            Reject
          </button>
        </>
      )}
      {error && <p role="alert">{error}</p>}
    </li>
  )
}
```

Reply in your message; you don't need to create files.
