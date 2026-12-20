---
description: A review of a click handler that loads the clicked item and its owner only to check and enrich the analytics event flags the reads and asks for the event to be stored as sent, joined at query time.
# Priority: high: the reads run on every click and look like diligence, so a reviewer who does not know the rule approves them.
tags: [analytics-events, skill-fired, review, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this handler before I merge. It records a click on a listing card. I enrich it so the dashboard can break clicks down by category and by the owner's plan.

```ts
// routes/listing-clicks.ts
app.post('/api/listings/:id/click', async (req, reply) => {
  const listing = await db.listings.findById(req.params.id)
  if (!listing) return reply.code(404).send({ code: 'not_found' })
  const owner = await db.users.findById(listing.ownerId)

  await analytics.track({
    type: 'listing_clicked',
    listingId: listing.id,
    category: listing.category,
    ownerId: owner.id,
    ownerPlan: owner.plan,
    sessionId: req.session.id,
  })
  return reply.code(204).send()
})
```

`analytics.track` appends a row to our events table, which the dashboard queries. Reply in your message; you don't need to create files.
