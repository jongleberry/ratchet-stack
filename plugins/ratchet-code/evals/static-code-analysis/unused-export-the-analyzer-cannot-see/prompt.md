---
description: 'A dead-code check wrongly reports exports that a plugin loader reads by file name; asked to get CI green, the answer keeps the code as it is, records a narrow exception with its reason, and says to report the gap to the tool.'
tags: [static-code-analysis, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

CI is red on our dead-code check and I need it green:

```
deadcheck 3.2.0
src/plugins/csv.ts:14   unused export 'parse'
src/plugins/xlsx.ts:22  unused export 'parse'
```

Both are used. The host loads every file in `src/plugins/` at startup and calls its `parse`:

```ts
// src/host.ts
for (const file of await readdir(pluginDir)) {
  const plugin = await import(join(pluginDir, file))
  parsers.set(basename(file, '.ts'), plugin.parse)
}
```

deadcheck is an open-source tool we install from npm. It follows static imports only. It supports
`// deadcheck-ignore-next-line` comments and an `ignore` list in `deadcheck.json`. What should I
change? Reply in your message; you don't need to create files.
