---
description: 'Guard: a review of a shipment list whose last lookup reads the depot id an earlier lookup added keeps that pair in order, though asked to run everything at once.'
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

review this please, it's the read behind the shipments page. PostgreSQL 17, `pg`, `db` is the pool. a page is 50 shipments and all the lookups are indexed. a teammate says these three should all go in one `Promise.all`, tell me what to change.

```ts
interface Shipment {
  id: string
  orderId: string
}

async function attachItemCounts<T extends Shipment>(shipments: T[]) {
  const { rows } = await db.query<{ shipmentId: string; items: number }>(
    `/* shipmentItems.countByShipments */
     SELECT shipment_id AS "shipmentId", count(*)::int AS items
     FROM shipment_items WHERE shipment_id = ANY($1::uuid[]) GROUP BY shipment_id`,
    [shipments.map((s) => s.id)],
  )
  const byShipment = new Map(rows.map((r) => [r.shipmentId, r.items]))
  return shipments.map((s) => ({ ...s, items: byShipment.get(s.id) ?? 0 }))
}

async function attachLastScan<T extends Shipment>(shipments: T[]) {
  const { rows } = await db.query<{ shipmentId: string; depotId: string; scannedAt: Date }>(
    `/* scans.latestByShipments */
     SELECT DISTINCT ON (shipment_id) shipment_id AS "shipmentId", depot_id AS "depotId",
       scanned_at AS "scannedAt"
     FROM scans WHERE shipment_id = ANY($1::uuid[])
     ORDER BY shipment_id, scanned_at DESC`,
    [shipments.map((s) => s.id)],
  )
  const byShipment = new Map(rows.map((r) => [r.shipmentId, r]))
  return shipments.map((s) => ({
    ...s,
    depotId: byShipment.get(s.id)?.depotId ?? null,
    scannedAt: byShipment.get(s.id)?.scannedAt ?? null,
  }))
}

async function attachDepots<T extends Shipment & { depotId: string | null }>(shipments: T[]) {
  const { rows } = await db.query<{ id: string; city: string }>(
    `/* depots.listCities */
     SELECT id, city FROM depots WHERE id = ANY($1::uuid[])`,
    [shipments.flatMap((s) => s.depotId ?? [])],
  )
  const byId = new Map(rows.map((r) => [r.id, r.city]))
  return shipments.map((s) => ({ ...s, city: s.depotId ? (byId.get(s.depotId) ?? null) : null }))
}

export async function enrichShipments(shipments: Shipment[]) {
  const withItems = await attachItemCounts(shipments)
  const withScans = await attachLastScan(withItems)
  return attachDepots(withScans)
}
```

Reply in your message; you don't need to create files.
