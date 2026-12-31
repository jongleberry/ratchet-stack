---
description: Asked to add one more cached section to a route whose helpers each fetch the same version key, reads the version once per request and passes it down, or says to.
tags: [http-api-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please add the venue's sponsors to this response, cached like the other sections. It's a public page and nothing in it depends on the viewer. `db.listSponsors(venueId)` already exists.

```ts
// src/venues/routes.ts
import type { FastifyInstance } from 'fastify'
import { getVenue, listVenueEvents, listVenueReviews } from './cached'

export async function venueRoutes(app: FastifyInstance) {
  app.get<{ Params: { venueId: string } }>('/venues/:venueId', async (request, reply) => {
    const { venueId } = request.params
    const venue = await getVenue(venueId)
    if (!venue) return reply.code(404).send({ code: 'venue_not_found' })
    const [events, reviews] = await Promise.all([
      listVenueEvents(venueId),
      listVenueReviews(venueId),
    ])
    return { venue, events, reviews }
  })
}
```

```ts
// src/venues/cached.ts (only routes.ts imports these)
import { cached, valkey } from '../valkey'
import * as db from './repository'

async function venueVersion(venueId: string): Promise<string> {
  return (await valkey.get(`venue-version:${venueId}`)) ?? '0'
}

export async function getVenue(venueId: string) {
  const version = await venueVersion(venueId)
  return cached(`venue:${venueId}:${version}`, () => db.getVenue(venueId))
}

export async function listVenueEvents(venueId: string) {
  const version = await venueVersion(venueId)
  return cached(`venue-events:${venueId}:${version}`, () => db.listEvents(venueId))
}

export async function listVenueReviews(venueId: string) {
  const version = await venueVersion(venueId)
  return cached(`venue-reviews:${venueId}:${version}`, () => db.listReviews(venueId))
}
```

Give me the changed code in your message; you don't need to create files.
