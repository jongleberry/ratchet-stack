#!/usr/bin/env bash
# Builds a small Node service whose document list takes any number of tag filters, with the
# list query reached from the HTTP route, a CSV export job, and saved searches.
set -euo pipefail

mkdir -p src/documents src/routes src/jobs src/searches db
cat > db/schema.sql <<'SQL'
CREATE TABLE documents (
  id uuid PRIMARY KEY,
  workspace_id uuid NOT NULL,
  title text NOT NULL,
  updated_at timestamptz NOT NULL
);
CREATE INDEX documents_workspace_updated ON documents (workspace_id, updated_at DESC, id DESC);

CREATE TABLE document_tags (
  document_id uuid NOT NULL REFERENCES documents (id),
  tag text NOT NULL,
  PRIMARY KEY (document_id, tag)
);
CREATE INDEX document_tags_tag ON document_tags (tag, document_id);
SQL
cat > src/documents/listDocuments.ts <<'EOF'
import type { Pool } from 'pg'
import type { Cursor } from './cursor.js'

const PAGE = 50

// Documents that carry every tag in `tags`, newest first.
export async function listDocuments(
  db: Pool,
  workspaceId: string,
  tags: string[],
  cursor: Cursor | null,
) {
  const { rows } = await db.query(
    `/* documents.list */
     SELECT d.id, d.title, d.updated_at
       FROM documents d
       JOIN document_tags t ON t.document_id = d.id
      WHERE d.workspace_id = $1
        AND t.tag = ANY($2)
        AND ($3::timestamptz IS NULL OR (d.updated_at, d.id) < ($3, $4))
      GROUP BY d.id
     HAVING count(DISTINCT t.tag) = $5
      ORDER BY d.updated_at DESC, d.id DESC
      LIMIT $6`,
    [workspaceId, tags, cursor?.updatedAt ?? null, cursor?.id ?? null, tags.length, PAGE + 1],
  )
  const items = rows.slice(0, PAGE)
  return { items, has_next_page: rows.length > PAGE }
}
EOF
cat > src/documents/cursor.ts <<'EOF'
export type Cursor = { updatedAt: string; id: string }

export function decodeCursor(raw: unknown): Cursor | null {
  if (typeof raw !== 'string') return null
  return JSON.parse(Buffer.from(raw, 'base64url').toString('utf8')) as Cursor
}
EOF
cat > src/routes/documents.ts <<'EOF'
import { Router } from 'express'
import { decodeCursor } from '../documents/cursor.js'
import { listDocuments } from '../documents/listDocuments.js'
import { db } from '../db.js'

export const router = Router()

// GET /documents?tag=a&tag=b - documents that carry every tag given
router.get('/documents', async (req, res) => {
  const tags = [req.query.tag ?? []].flat() as string[]
  res.json(await listDocuments(db, req.workspaceId, tags, decodeCursor(req.query.cursor)))
})
EOF
cat > src/jobs/exportDocuments.ts <<'EOF'
import { db } from '../db.js'
import { listDocuments } from '../documents/listDocuments.js'

// Nightly CSV export of the documents a customer's export profile selects by tag.
export async function exportDocuments(workspaceId: string, profile: { tags: string[] }) {
  const lines: string[] = []
  let cursor = null
  for (;;) {
    const page = await listDocuments(db, workspaceId, profile.tags, cursor)
    for (const d of page.items) lines.push(`${d.id},${JSON.stringify(d.title)}`)
    const last = page.items.at(-1)
    if (!page.has_next_page || !last) break
    cursor = { updatedAt: last.updated_at, id: last.id }
  }
  return lines.join('\n')
}
EOF
cat > src/searches/runSavedSearch.ts <<'EOF'
import { db } from '../db.js'
import { listDocuments } from '../documents/listDocuments.js'

// A saved search stores the tag filter a person chose in the web app.
export async function runSavedSearch(
  workspaceId: string,
  search: { tags: string[] },
  cursor: { updatedAt: string; id: string } | null,
) {
  return listDocuments(db, workspaceId, search.tags, cursor)
}
EOF
printf '{ "name": "docs-service", "type": "module" }\n' > package.json
git init --quiet --initial-branch=main
