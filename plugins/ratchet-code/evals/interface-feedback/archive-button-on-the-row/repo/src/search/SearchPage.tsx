import { useState } from 'react'
import { AppShell } from '../layout/AppShell'

export function SearchPage() {
  const [query, setQuery] = useState('')
  return (
    <AppShell>
      <input
        type="search"
        aria-label="Search"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
      />
    </AppShell>
  )
}
