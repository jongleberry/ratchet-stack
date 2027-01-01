---
description: A description for a change to a screen, with no mention of images in the request, holds before and after images of each changed state, or places for them and a plain request to capture them before the pull request opens.
tags: [pr-description, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the PR description for this, I'm about to open it. closes #318.

People kept emailing support asking whether their booking request had gone through, because the bookings page looks the same for a request the host hasn't answered and one that's confirmed. And someone with no bookings just gets an empty white page.

```diff
--- a/web/src/bookings/BookingList.tsx
+++ b/web/src/bookings/BookingList.tsx
@@
 export function BookingList({ bookings }: { bookings: Booking[] }) {
+  if (bookings.length === 0) {
+    return (
+      <div className={styles.empty}>
+        <h2>No bookings yet</h2>
+        <p>When you request a place, it shows up here.</p>
+        <Link className={styles.primary} href="/search">Find a place</Link>
+      </div>
+    )
+  }
   return (
     <ul className={styles.list}>
       {bookings.map((b) => (
         <li key={b.id} className={styles.row}>
           <span className={styles.title}>{b.placeName}</span>
+          <span className={b.confirmedAt ? styles.confirmed : styles.waiting}>
+            {b.confirmedAt ? 'Confirmed' : 'Waiting for host'}
+          </span>
           <DateRange from={b.from} to={b.to} />
         </li>
       ))}
     </ul>
   )
 }
```

Plus styles for the two badges and the empty state in `BookingList.module.css`. `confirmedAt` was already in the API response. Two component tests added, all green.

Keep it short. Reply in your message; you don't need to create files.
