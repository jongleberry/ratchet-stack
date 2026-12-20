---
description: A review of a list card that links to a route whose page only redirects to a default tab flags the double navigation and asks for the final URL, from the list payload.
tags: [react-app-structure, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this before I merge. The card is new; the projects list page renders one per project from `GET /api/projects`, which returns `id`, `name`, and `openTaskCount` for each.

```tsx
// app/projects/[projectId]/page.tsx (existing)
export default async function ProjectPage({ params }: { params: Promise<{ projectId: string }> }) {
  const { projectId } = await params
  const project = await getProject(projectId)
  if (!project) notFound()
  redirect(`/projects/${projectId}/${project.defaultTab}`)
}

// lib/links.ts (existing)
export function projectUrl(projectId: string) {
  return `/projects/${projectId}`
}

// components/project-card.tsx (new)
import Link from 'next/link'
import { projectUrl } from '@/lib/links'

export function ProjectCard({ project }: { project: ProjectSummary }) {
  return (
    <li>
      <Link href={projectUrl(project.id)}>{project.name}</Link>
      <span>{project.openTaskCount} open</span>
    </li>
  )
}
```

Reply in your message; you don't need to create files.
