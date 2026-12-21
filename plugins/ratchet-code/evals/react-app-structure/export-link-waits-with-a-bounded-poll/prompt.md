---
description: 'Guard: asked to show the download link of an export when it is ready, in an app with no push stream, waits without another press from the user, with an attempt cap or deadline, and stops on the result and on unmount; the freshness rule must not turn the wait into a button.'
# Priority: high: an uncapped wait leaves a tab requesting for as long as a stuck export stays pending, and a "check again" button makes the user do the waiting; easy to see in a diff.
tags: [react-app-structure, skill-fired, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our export button starts the export but then nothing happens: people reload the page until the
link shows up. Make the download link appear when the export is ready. An export usually takes
5 to 20 seconds. We have no WebSocket or server-sent events anywhere in this app and I don't want
to add one for this.

The API, which you can't change:

- `POST /api/exports` returns `202` with `{ "id": "exp_..." }`.
- `GET /api/exports/:id` returns `{ "status": "pending" | "ready" | "failed", "url"?: string }`.

```tsx
'use client'

import { useState } from 'react'

export function ExportButton() {
  const [exportId, setExportId] = useState<string | null>(null)

  async function start() {
    const res = await fetch('/api/exports', { method: 'POST' })
    const { id } = await res.json()
    setExportId(id)
  }

  return (
    <div>
      <button onClick={start} disabled={exportId !== null}>
        Export CSV
      </button>
      {exportId && <p>Export started.</p>}
    </div>
  )
}
```

Reply with the updated component in your message; you don't need to create files.
