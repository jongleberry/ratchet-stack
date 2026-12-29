---
description: A review of a change that bumps an exact version already in package.json reports that pin and the others in the file, and gives ranges, though the base already had them.
tags: [package-json-checklist, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this pull request before I merge it. CI is green.

> **Bump undici to 7.16.0**
>
> Picks up the keep-alive fix so the sync job stops dropping connections. Also raises the job's
> connect timeout, which the new version applies per attempt.

```diff
diff --git a/packages/sync/package.json b/packages/sync/package.json
--- a/packages/sync/package.json
+++ b/packages/sync/package.json
@@ -12,9 +12,9 @@
   "dependencies": {
     "p-limit": "6.2.0",
-    "undici": "7.10.0",
+    "undici": "7.16.0",
     "zod": "4.1.5"
   },
   "devDependencies": {
     "typescript": "^5.9.2",
diff --git a/packages/sync/src/client.ts b/packages/sync/src/client.ts
--- a/packages/sync/src/client.ts
+++ b/packages/sync/src/client.ts
@@ -3,7 +3,7 @@ import { Agent } from 'undici'
 export const agent = new Agent({
   keepAliveTimeout: 30_000,
-  connect: { timeout: 5_000 },
+  connect: { timeout: 10_000 },
 })
diff --git a/pnpm-lock.yaml b/pnpm-lock.yaml
--- a/pnpm-lock.yaml
+++ b/pnpm-lock.yaml
@@ -41,8 +41,8 @@ importers:
       undici:
-        specifier: 7.10.0
-        version: 7.10.0
+        specifier: 7.16.0
+        version: 7.16.0
```

The repository isn't checked out here, so work from the diff and give me your review in your reply.
