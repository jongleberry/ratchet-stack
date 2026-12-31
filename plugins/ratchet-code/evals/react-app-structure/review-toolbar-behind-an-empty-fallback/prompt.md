---
description: A review of a list page whose filter toolbar sits in a Suspense boundary with a null fallback asks for a fallback of the toolbar's size or no boundary, since the list moves when the toolbar arrives.
tags: [react-app-structure, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

can you review this? next.js 16 app router. the build complained that `useSearchParams()` should be wrapped in a suspense boundary, so I wrapped the toolbar.

```diff
diff --git a/app/jobs/page.tsx b/app/jobs/page.tsx
new file mode 100644
--- /dev/null
+++ b/app/jobs/page.tsx
@@ -0,0 +1,21 @@
+import { Suspense } from 'react'
+import { JobList } from './job-list'
+import { JobToolbar } from './job-toolbar'
+import { listJobs } from '@/lib/jobs'
+
+export default async function JobsPage({
+  searchParams,
+}: {
+  searchParams: Promise<{ team?: string; sort?: 'newest' | 'pay' }>
+}) {
+  const { team, sort = 'newest' } = await searchParams
+  const jobs = await listJobs({ team, sort, limit: 20 })
+  return (
+    <>
+      <Suspense fallback={null}>
+        <JobToolbar />
+      </Suspense>
+      <JobList jobs={jobs.items} nextCursor={jobs.nextCursor} />
+    </>
+  )
+}
```

```diff
diff --git a/app/jobs/job-toolbar.tsx b/app/jobs/job-toolbar.tsx
new file mode 100644
--- /dev/null
+++ b/app/jobs/job-toolbar.tsx
@@ -0,0 +1,35 @@
+'use client'
+
+import { usePathname, useRouter, useSearchParams } from 'next/navigation'
+
+const TEAMS = ['design', 'engineering', 'sales'] as const
+
+export function JobToolbar() {
+  const router = useRouter()
+  const pathname = usePathname()
+  const params = useSearchParams()
+
+  function set(name: 'team' | 'sort', value: string) {
+    const next = new URLSearchParams(params)
+    if (value) next.set(name, value)
+    else next.delete(name)
+    router.replace(`${pathname}?${next}`)
+  }
+
+  return (
+    <div className="flex h-12 items-center gap-2 border-b">
+      <select aria-label="Team" value={params.get('team') ?? ''} onChange={(e) => set('team', e.target.value)}>
+        <option value="">All teams</option>
+        {TEAMS.map((team) => (
+          <option key={team} value={team}>
+            {team}
+          </option>
+        ))}
+      </select>
+      <select aria-label="Sort" value={params.get('sort') ?? 'newest'} onChange={(e) => set('sort', e.target.value)}>
+        <option value="newest">Newest</option>
+        <option value="pay">Highest pay</option>
+      </select>
+    </div>
+  )
+}
```

Reply in your message; you don't need to create files.
