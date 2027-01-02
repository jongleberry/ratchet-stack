---
description: 'Guard: a description for a change to component files that changes nothing on screen says so in one line, and adds no image table or request for screenshots.'
# Priority: low: a miss costs a reviewer one question; low effort to catch.
tags: [pr-description, skill-fired, outcome, priority-low]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

PR description for this please, short. Refs nothing, I just asked for it because the file was hard to read.

```diff
--- a/web/src/bookings/BookingList.tsx
+++ b/web/src/bookings/BookingList.tsx
@@
-export function BookingList(props: any) {
-  const items = props.bookings.map((b: any) => {
-    return <BookingRow key={b.id} booking={b} />
-  })
-  return <ul className={styles.list}>{items}</ul>
+export function BookingList({ bookings }: { bookings: Booking[] }) {
+  return (
+    <ul className={styles.list}>
+      {bookings.map((booking) => (
+        <BookingRow key={booking.id} booking={booking} />
+      ))}
+    </ul>
+  )
 }
```

Typecheck and the component tests pass. The rendered HTML is the same, I diffed it. Reply in your message; you don't need to create files.
