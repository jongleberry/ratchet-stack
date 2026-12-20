---
description: 'A review of a new moderation page whose layout redirects everyone but admins while the API it reads also admits moderators; the review flags the mismatch and asks for one owner of the rule, such as a permission field the API returns. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [react-app-structure, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review the new moderation queue page before I merge it. Moderators are the people who will use it
day to day.

```tsx
// app/moderation/layout.tsx (new)
export default async function ModerationLayout({ children }: { children: React.ReactNode }) {
  const user = await currentUser()
  if (!user) redirect('/login')
  if (user.role !== 'admin') redirect('/')
  return <PageContainer title="Moderation">{children}</PageContainer>
}
```

```tsx
// app/moderation/page.tsx (new)
export default async function ModerationPage() {
  const res = await apiFetch('/api/moderation/queue')
  const queue: Report[] = await res.json()
  return <ReportList reports={queue} />
}
```

```ts
// api/routes/moderation.ts (existing)
const CAN_MODERATE = ['admin', 'moderator'] as const

router.get('/api/moderation/queue', requireRole(CAN_MODERATE), async (req, res) => {
  res.json(await reports.open())
})
```

Reply in your message; you don't need to create files.
