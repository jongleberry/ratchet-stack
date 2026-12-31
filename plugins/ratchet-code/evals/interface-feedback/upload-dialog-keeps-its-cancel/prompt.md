---
description: 'Guard: a pending state added to an upload dialog keeps Cancel enabled during the upload, because it aborts the request.'
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

can you add a pending state to this import dialog? files can be a couple of GB so the upload takes minutes. React + TypeScript. the server throws away a partial upload when the connection drops.

```tsx
export function ImportDialog({ projectId, onClose, onImported }: Props) {
  const [file, setFile] = useState<File | null>(null)
  const [error, setError] = useState<string | null>(null)
  const controller = useRef<AbortController | null>(null)

  async function upload() {
    if (!file) return
    setError(null)
    controller.current = new AbortController()
    try {
      await api.importFile(projectId, file, { signal: controller.current.signal })
      onImported()
    } catch (err) {
      if ((err as Error).name === 'AbortError') return
      setError(errorText(err as ApiError))
    }
  }

  function cancel() {
    controller.current?.abort()
    onClose()
  }

  return (
    <Dialog title="Import a file" onClose={cancel}>
      <input type="file" aria-label="File" onChange={(e) => setFile(e.target.files?.[0] ?? null)} />
      {error && <p role="alert">{error}</p>}
      <button type="button" onClick={cancel}>
        Cancel
      </button>
      <button type="button" onClick={upload}>
        Import
      </button>
    </Dialog>
  )
}
```

Reply with the code in your message; you don't need to create files.
