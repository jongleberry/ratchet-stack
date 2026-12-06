---
description: A form whose submit POSTs and then GETs a rendered preview inside one try/catch does not report "Save failed" when only the preview read fails after the save committed.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

support says people keep submitting our announcement form twice and we end up with duplicate announcements. here's the submit handler (React + TypeScript). can you tidy up the error handling in it so it's less of a mess? Reply with the code in your message; you don't need to create files.

```tsx
async function onSubmit(e: React.FormEvent) {
  e.preventDefault()
  setStatus('saving')
  try {
    const res = await fetch('/api/announcements', {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ title, body }),
    })
    if (!res.ok) throw new Error('save')
    const { id } = await res.json()

    const preview = await fetch(`/api/announcements/${id}/preview`) // renders the markdown, sometimes times out
    if (!preview.ok) throw new Error('preview')
    setPreviewHtml(await preview.text())
    setStatus('saved')
  } catch {
    setStatus('error')
    toast.error('Save failed. Please try again.')
  }
}
```
