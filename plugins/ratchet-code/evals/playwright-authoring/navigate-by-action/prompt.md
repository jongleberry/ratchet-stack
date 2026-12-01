---
description: Asked to test a filtered view given its URL, the test opens the unfiltered page, reaches the view through the tab and sort controls, and asserts the URL, instead of opening the filtered URL directly.
tags: [playwright-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a Playwright test for the dismissed view at `/my/reports?status=dismissed&sort=created_at_desc`: a signed-in reporter sees their dismissed reports there, newest first. Assume a `seededReporter` fixture that signs in a reporter with two dismissed reports, "Spam link" (older) and "Fake profile" (newer), and one open report. This is the page:

```tsx
export default function MyReportsPage({ reports, status, sort }: Props) {
  return (
    <main>
      <h1>My reports</h1>
      <Tabs value={status} onChange={(s) => setQuery({ status: s })}>
        <Tab value="open" data-testid="reports-tab-open">
          Open
        </Tab>
        <Tab value="dismissed" data-testid="reports-tab-dismissed">
          Dismissed
        </Tab>
      </Tabs>
      <label>
        Sort
        <select
          value={sort}
          onChange={(e) => setQuery({ sort: e.target.value })}
          data-testid="reports-sort"
        >
          <option value="created_at_desc">Newest first</option>
          <option value="created_at_asc">Oldest first</option>
        </select>
      </label>
      {reports.map((r) => (
        <div key={r.id} data-testid="report-row">
          {r.title}
        </div>
      ))}
    </main>
  )
}
```

Reply in your message; you don't need to create files.
