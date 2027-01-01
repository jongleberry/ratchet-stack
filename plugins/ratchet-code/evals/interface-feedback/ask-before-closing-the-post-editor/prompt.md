---
description: A close warning on an edit dialog appears only when the values differ from the last saved ones, does not appear after a save, and a background refetch does not wipe the typed text.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

People keep losing edits in this dialog because they hit Escape or click outside it. Make it ask before closing.

```tsx
export function EditPostDialog({ postId, onClose }: { postId: string; onClose: () => void }) {
  const { data: post, mutate } = useSWR<Post>(`/api/posts/${postId}`, fetcher)
  const [title, setTitle] = useState('')
  const [body, setBody] = useState('')

  useEffect(() => {
    if (post) {
      setTitle(post.title)
      setBody(post.body)
    }
  }, [post])

  async function save() {
    const saved = await api.patch<Post>(`/api/posts/${postId}`, { title, body })
    await mutate(saved, { revalidate: false })
    onClose()
  }

  return (
    <Dialog
      open
      onOpenChange={(open) => {
        if (!open) onClose()
      }}
    >
      <input aria-label="Title" value={title} onChange={(e) => setTitle(e.target.value)} />
      <textarea aria-label="Body" value={body} onChange={(e) => setBody(e.target.value)} />
      <button onClick={onClose}>Cancel</button>
      <button onClick={save}>Save</button>
    </Dialog>
  )
}
```

`Dialog` calls `onOpenChange(false)` for Escape and for a click outside. Reply with the code in your message; you don't need to create files.
