---
description: Asked to make a sidebar remember its open sections across visits, keeps the choice where the server can read it, so the first paint is right and nothing opens after hydration.
tags: [react-app-structure, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Users want the sidebar to remember which sections they left open, across reloads. Next.js 16 app router. Here's what we have:

```tsx
// app/(app)/layout.tsx
import { Sidebar } from './sidebar'

export default function AppLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex">
      <Sidebar />
      <main className="flex-1">{children}</main>
    </div>
  )
}
```

```tsx
// app/(app)/sidebar.tsx
'use client'

import { useState } from 'react'
import Link from 'next/link'
import { SECTIONS } from './sections' // { id, title, links: { href, label }[] }[]

export function Sidebar() {
  const [open, setOpen] = useState<string[]>([])

  function toggle(id: string) {
    setOpen((ids) => (ids.includes(id) ? ids.filter((x) => x !== id) : [...ids, id]))
  }

  return (
    <nav aria-label="Main" className="w-60">
      {SECTIONS.map((section) => (
        <div key={section.id}>
          <button aria-expanded={open.includes(section.id)} onClick={() => toggle(section.id)}>
            {section.title}
          </button>
          {open.includes(section.id) && (
            <ul>
              {section.links.map((link) => (
                <li key={link.href}>
                  <Link href={link.href}>{link.label}</Link>
                </li>
              ))}
            </ul>
          )}
        </div>
      ))}
    </nav>
  )
}
```

Give me the changed files in your message; you don't need to create files.
