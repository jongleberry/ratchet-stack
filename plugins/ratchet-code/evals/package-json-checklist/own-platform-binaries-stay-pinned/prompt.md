---
description: A review of a CLI package's release bump leaves the exact pins on its own platform binaries alone, and still reports the exact pin on another project's package.
tags: [package-json-checklist, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this change to our CLI's npm package before I merge it. The four `acme-lint-*`
packages hold the compiled binary for each platform, and our release job publishes them together
with this one. `pnpm-lock.yaml` is committed and updated in the same change; I left it out below.

```diff
diff --git a/npm/acme-lint/package.json b/npm/acme-lint/package.json
--- a/npm/acme-lint/package.json
+++ b/npm/acme-lint/package.json
@@ -1,6 +1,6 @@
 {
   "name": "acme-lint",
-  "version": "2.7.0",
+  "version": "2.8.0",
   "license": "MIT",
   "bin": { "acme-lint": "bin/acme-lint.js" },
   "files": ["bin"],
@@ -8,12 +8,12 @@
   "dependencies": {
-    "detect-libc": "2.0.3"
+    "detect-libc": "2.0.4"
   },
   "optionalDependencies": {
-    "acme-lint-darwin-arm64": "2.7.0",
-    "acme-lint-linux-arm64-gnu": "2.7.0",
-    "acme-lint-linux-x64-gnu": "2.7.0",
-    "acme-lint-win32-x64-msvc": "2.7.0"
+    "acme-lint-darwin-arm64": "2.8.0",
+    "acme-lint-linux-arm64-gnu": "2.8.0",
+    "acme-lint-linux-x64-gnu": "2.8.0",
+    "acme-lint-win32-x64-msvc": "2.8.0"
   }
 }
```

The repository isn't checked out here, so work from the diff and give me your review in your reply.
