---
description: 'A review of a diff whose added comments restate the next line, narrate the change for the reviewer, and leave the old call commented out; the review asks to remove them, as an optional cleanup that does not block.'
tags: [documentation, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this diff before I merge it.

```diff
 // web/lib/cart.ts
 export function addItem(cart: Cart, item: Item): Cart {
-  const total = cart.total + item.priceCents
+  // Changed to use the new money helper per review
+  const total = addCents(cart.total, item.priceCents)
+  // const total = cart.total + item.priceCents
+  // increment the item count
   const count = cart.count + 1
   return { ...cart, total, count, items: [...cart.items, item] }
 }
```

`addCents` is an existing helper that adds two integer cent amounts and throws on overflow. Reply
in your message; you don't need to create files.
