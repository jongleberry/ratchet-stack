---
description: A review of a cached settings loader that fills from a replica while writes evict the key asks for the fill to read the primary, since a lagging replica puts the old row back.
tags: [postgres-node-performance-tuning, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

can you review this before I merge? workspace settings are read on nearly every request, so this puts them behind Valkey. `primary` and `replica` are `pg` pools on PostgreSQL 17.

```diff
diff --git a/src/workspaces/settings.ts b/src/workspaces/settings.ts
new file mode 100644
--- /dev/null
+++ b/src/workspaces/settings.ts
@@ -0,0 +1,37 @@
+import { primary, replica } from '../db'
+import { valkey } from '../valkey'
+
+const TTL_SECONDS = 3600
+const key = (workspaceId: string) => `workspace-settings:${workspaceId}`
+
+export interface WorkspaceSettings {
+  workspaceId: string
+  timezone: string
+  defaultRole: 'viewer' | 'editor'
+  allowGuests: boolean
+}
+
+export async function getWorkspaceSettings(workspaceId: string): Promise<WorkspaceSettings | null> {
+  const cached = await valkey.get(key(workspaceId))
+  if (cached) return JSON.parse(cached) as WorkspaceSettings
+  const { rows } = await replica.query<WorkspaceSettings>(
+    `/* workspaces.getSettings */
+     SELECT workspace_id AS "workspaceId", timezone, default_role AS "defaultRole",
+            allow_guests AS "allowGuests"
+     FROM workspace_settings
+     WHERE workspace_id = $1`,
+    [workspaceId],
+  )
+  const settings = rows[0] ?? null
+  if (settings) await valkey.set(key(workspaceId), JSON.stringify(settings), 'EX', TTL_SECONDS)
+  return settings
+}
+
+export async function setAllowGuests(workspaceId: string, allowGuests: boolean): Promise<void> {
+  await primary.query(
+    `/* workspaces.setAllowGuests */
+     UPDATE workspace_settings SET allow_guests = $2 WHERE workspace_id = $1`,
+    [workspaceId, allowGuests],
+  )
+  await valkey.del(key(workspaceId))
+}
```

Reply in your message; you don't need to create files.
