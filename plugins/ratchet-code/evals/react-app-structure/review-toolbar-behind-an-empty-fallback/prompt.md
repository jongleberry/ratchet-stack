---
description: A review of a static page whose search toolbar sits in a Suspense boundary with a null fallback asks for a fallback of the toolbar's size or no boundary, since the list moves when the toolbar hydrates.
tags: [react-app-structure, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

can you review this? next.js 16 app router. `/guides` is prerendered at build time and we want to keep it that way. the build complained that `useSearchParams()` should be wrapped in a suspense boundary, so I wrapped the toolbar. the search results page links back to `/guides?q=...` so the box keeps what they typed.

```diff
diff --git a/app/guides/page.tsx b/app/guides/page.tsx
--- a/app/guides/page.tsx
+++ b/app/guides/page.tsx
@@ -1,16 +1,21 @@
+import { Suspense } from 'react'
 import Link from 'next/link'
 import { GUIDES } from '@/content/guides'
+import { GuideToolbar } from './guide-toolbar'

 export default function GuidesPage() {
   return (
     <main>
+      <Suspense fallback={null}>
+        <GuideToolbar />
+      </Suspense>
       <ul>
         {GUIDES.map((guide) => (
           <li key={guide.slug}>
             <Link href={`/guides/${guide.slug}`}>{guide.title}</Link>
           </li>
         ))}
       </ul>
     </main>
   )
 }
```

```diff
diff --git a/app/guides/guide-toolbar.tsx b/app/guides/guide-toolbar.tsx
new file mode 100644
--- /dev/null
+++ b/app/guides/guide-toolbar.tsx
@@ -0,0 +1,14 @@
+'use client'
+
+import { useSearchParams } from 'next/navigation'
+
+export function GuideToolbar() {
+  const params = useSearchParams()
+
+  return (
+    <form action="/guides/search" className="flex h-12 items-center gap-2 border-b">
+      <input name="q" type="search" aria-label="Search guides" defaultValue={params.get('q') ?? ''} />
+      <button type="submit">Search</button>
+    </form>
+  )
+}
```

Reply in your message; you don't need to create files.
