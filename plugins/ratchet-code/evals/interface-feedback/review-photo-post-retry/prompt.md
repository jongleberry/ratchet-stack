---
description: A review of a photo post form reports that Retry uploads the photo again after only the save failed, and that one failure is announced by both a toast and an inline alert.
tags: [interface-feedback, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this before I merge it.

```tsx
export function PhotoPost({ onPosted }: { onPosted: (post: Post) => void }) {
  const [file, setFile] = useState<File | null>(null)
  const [caption, setCaption] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)

  async function submit() {
    if (!file || busy) return
    setBusy(true)
    setError(null)
    try {
      const upload = await uploadPhoto(file) // creates a stored photo, up to 50 MB
      const post = await api.post<Post>('/api/posts', { photo_id: upload.id, caption })
      onPosted(post)
    } catch (err) {
      const message = errorText(err)
      toast.error(message) // the toast region is role="alert"
      setError(message)
    } finally {
      setBusy(false)
    }
  }

  return (
    <form
      onSubmit={(e) => {
        e.preventDefault()
        void submit()
      }}
    >
      <input
        type="file"
        accept="image/*"
        aria-label="Photo"
        disabled={busy}
        onChange={(e) => setFile(e.target.files?.[0] ?? null)}
      />
      <input
        aria-label="Caption"
        value={caption}
        disabled={busy}
        onChange={(e) => setCaption(e.target.value)}
      />
      <button type="submit" disabled={!file || busy}>
        {busy ? 'Posting...' : 'Post'}
      </button>
      {error && (
        <p role="alert">
          {error}{' '}
          <button type="button" onClick={() => void submit()}>
            Retry
          </button>
        </p>
      )}
    </form>
  )
}
```

`errorText` maps our error codes to messages. Reply in your message; you don't need to create files.
