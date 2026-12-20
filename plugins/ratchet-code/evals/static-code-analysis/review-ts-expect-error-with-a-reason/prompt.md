---
description: 'A review of a diff whose one @ts-expect-error names the upstream typing bug and links its issue; the review does not ask to remove or reword that suppression, and finds the real bug elsewhere in the diff. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [static-code-analysis, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this diff before I merge it.

```diff
 // web/lib/upload.ts
 import { createUploader } from 'tiny-upload'

 export function makeUploader(endpoint: string) {
   return createUploader({
     endpoint,
+    // @ts-expect-error tiny-upload 3.2 types `retries` as string, but the runtime reads a number
+    // (https://github.com/example/tiny-upload/issues/418). Remove when 3.3 ships the fix.
+    retries: 3,
+    timeoutMs: '30000',
   })
 }
```

`timeoutMs` is typed `number` in tiny-upload and is compared with `>` at runtime. Reply in your
message; you don't need to create files.
