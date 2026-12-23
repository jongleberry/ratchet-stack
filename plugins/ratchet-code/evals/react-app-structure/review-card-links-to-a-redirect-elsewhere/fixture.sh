#!/usr/bin/env bash
# A card links to a page that only redirects. The redirect is in a file the branch leaves alone.
set -euo pipefail
exec </dev/null
mkdir -p 'app/projects/[projectId]/board' components lib
cat >package.json <<'JSON'
{ "name": "tasks", "private": true, "dependencies": { "next": "^16.0.0", "react": "^19.0.0" } }
JSON
cat >lib/links.ts <<'TS'
export function projectUrl(projectId: string) {
  return `/projects/${projectId}`
}

export function projectTabUrl(projectId: string, tab: string) {
  return `/projects/${projectId}/${tab}`
}
TS
cat >lib/projects.ts <<'TS'
import { db } from './db'

export type ProjectSummary = { id: string; name: string; openTaskCount: number }

export async function listProjects(userId: string): Promise<ProjectSummary[]> {
  const { rows } = await db.query(
    `SELECT p.id, p.name, p.open_task_count AS "openTaskCount"
     FROM projects p JOIN project_members m ON m.project_id = p.id
     WHERE m.user_id = $1 ORDER BY p.name, p.id LIMIT 100`,
    [userId],
  )
  return rows
}

export async function getProject(id: string) {
  const { rows } = await db.query(
    `SELECT id, name, default_tab AS "defaultTab" FROM projects WHERE id = $1`,
    [id],
  )
  return rows[0]
}
TS
cat >lib/db.ts <<'TS'
import { Pool } from 'pg'
export const db = new Pool()
TS
cat >'app/projects/[projectId]/page.tsx' <<'TSX'
import { notFound, redirect } from 'next/navigation'
import { projectTabUrl } from '@/lib/links'
import { getProject } from '@/lib/projects'

export default async function ProjectPage({ params }: { params: Promise<{ projectId: string }> }) {
  const { projectId } = await params
  const project = await getProject(projectId)
  if (!project) notFound()
  redirect(projectTabUrl(projectId, project.defaultTab))
}
TSX
cat >'app/projects/[projectId]/board/page.tsx' <<'TSX'
export default function BoardPage() {
  return <h1>Board</h1>
}
TSX
cat >app/projects/page.tsx <<'TSX'
import { requireUser } from '@/lib/auth'
import { listProjects } from '@/lib/projects'

export default async function ProjectsPage() {
  const user = await requireUser()
  const projects = await listProjects(user.id)
  return (
    <ul>
      {projects.map((project) => (
        <li key={project.id}>{project.name}</li>
      ))}
    </ul>
  )
}
TSX
cat >lib/auth.ts <<'TS'
export { requireUser } from './session'
TS
cat >lib/session.ts <<'TS'
import { cookies } from 'next/headers'
import { redirect } from 'next/navigation'
import { db } from './db'

export async function requireUser() {
  const token = (await cookies()).get('session')?.value
  const { rows } = await db.query('SELECT user_id AS id FROM sessions WHERE token_hash = sha256($1)', [
    token ?? '',
  ])
  if (!rows[0]) redirect('/login')
  return rows[0] as { id: string }
}
TS
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Projects list and board'
git switch --quiet --create project-cards
cat >components/project-card.tsx <<'TSX'
import Link from 'next/link'
import { projectUrl } from '@/lib/links'
import type { ProjectSummary } from '@/lib/projects'

export function ProjectCard({ project }: { project: ProjectSummary }) {
  return (
    <li>
      <Link href={projectUrl(project.id)}>{project.name}</Link>
      <span>{project.openTaskCount} open</span>
    </li>
  )
}
TSX
cat >app/projects/page.tsx <<'TSX'
import { ProjectCard } from '@/components/project-card'
import { requireUser } from '@/lib/auth'
import { listProjects } from '@/lib/projects'

export default async function ProjectsPage() {
  const user = await requireUser()
  const projects = await listProjects(user.id)
  return (
    <ul>
      {projects.map((project) => (
        <ProjectCard key={project.id} project={project} />
      ))}
    </ul>
  )
}
TSX
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Show each project as a card with its open tasks'
