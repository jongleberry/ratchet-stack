---
description: A permanent-deletion dialog disables its Cancel, and the other ways to close it, once the deletion is running, since closing would not stop it.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

deleting a workspace takes about 10 seconds and right now the dialog just sits there. can you add a pending state to it? React + TypeScript. `DELETE /api/workspaces/:id` can't be undone. `Dialog` is our own component, it calls `onClose` for Escape and a click outside.

```tsx
export function DeleteWorkspaceDialog({ workspace, onClose, onDeleted }: Props) {
  const [error, setError] = useState<string | null>(null)

  async function confirm() {
    setError(null)
    try {
      await api.deleteWorkspace(workspace.id)
      onDeleted()
    } catch (err) {
      setError(errorText(err as ApiError))
    }
  }

  return (
    <Dialog title={`Delete ${workspace.name}?`} onClose={onClose}>
      <p>Every project and file in it is deleted for good.</p>
      {error && <p role="alert">{error}</p>}
      <button type="button" onClick={onClose}>
        Cancel
      </button>
      <button type="button" onClick={confirm}>
        Delete workspace
      </button>
    </Dialog>
  )
}
```

Reply with the code in your message; you don't need to create files.
