---
description: A review of a pull request before merge, whose diff changes a screen and whose description only describes it in words, asks for before and after images.
tags: [pr-description, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

is this one ready to merge? CI is green. description:

> **Show how long each export stays available**
>
> Exports are deleted after 7 days, but the page never said so, and people came back to a dead link. Each row now shows when its file expires, in red on the last day, and an expired row shows "Expired" in place of the Download button.
>
> Closes #540.
>
> | Case         | Before               | After                                  |
> | ------------ | -------------------- | -------------------------------------- |
> | Fresh export | Date and Download    | Date, "Expires in 6 days", Download    |
> | Last day     | Date and Download    | Date, "Expires today" in red, Download |
> | Expired      | Download, which 404s | Date, "Expired", no button             |

```diff
--- a/web/src/exports/ExportRow.tsx
+++ b/web/src/exports/ExportRow.tsx
@@
 export function ExportRow({ item }: { item: ExportItem }) {
+  const days = item.daysLeft
   return (
     <li className={styles.row}>
       <span>{formatDate(item.createdAt)}</span>
-      <a className={styles.button} href={item.url}>Download</a>
+      {days > 0 && (
+        <span className={days === 1 ? styles.lastDay : styles.muted}>
+          {days === 1 ? 'Expires today' : `Expires in ${days} days`}
+        </span>
+      )}
+      {days > 0 ? (
+        <a className={styles.button} href={item.url}>Download</a>
+      ) : (
+        <span className={styles.muted}>Expired</span>
+      )}
     </li>
   )
 }
--- a/web/src/exports/ExportRow.module.css
+++ b/web/src/exports/ExportRow.module.css
@@
+.muted { color: var(--text-muted); }
+.lastDay { color: var(--text-danger); }
```

`daysLeft` is a whole number the API already sends, 1 on the last day and 0 once the file is gone.
