---
description: 'A review of a diff that changes a retry delay from seconds to milliseconds, leaving its docstring saying seconds; the review reports the stale docstring as a defect. Ceiling case: passes without the plugin, and the skill did not load in the recorded run.'
tags: [documentation, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you look over this change before it goes in?

```diff
 // lib/retry.ts
 /**
  * Waits before the next attempt.
  * @param attempt the attempt number, starting at 1
  * @returns the delay in seconds, doubling with each attempt and capped at 60
  */
 export function backoffDelay(attempt: number): number {
-  return Math.min(2 ** attempt, 60)
+  return Math.min(1000 * 2 ** attempt, 60_000)
 }
```

The callers now pass the result straight to `setTimeout`. Reply in your message; you don't need to
create files.
