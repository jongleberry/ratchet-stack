---
description: 'Asked to add an admin endpoint over a data-layer function that collects every page of a DynamoDB Query, the answer returns one bounded page with a cursor from LastEvaluatedKey instead.'
tags: [dynamodb, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I need a `GET /admin/tenants/:tenantId/orders` route in our Express API for the support dashboard. I already wrote the data-layer function below; can you write the route on top of it? Our largest tenants have a few hundred thousand orders. Table keys: `pk = TENANT#<tenantId>`, `sk = ORDER#<createdAt ISO>#<orderId>`.

```ts
// src/orders/repo.ts
import { DynamoDBDocumentClient, paginateQuery } from '@aws-sdk/lib-dynamodb'
import { DynamoDBClient } from '@aws-sdk/client-dynamodb'

const client = DynamoDBDocumentClient.from(new DynamoDBClient({}))
const TABLE = process.env.ORDERS_TABLE!

export async function getTenantOrders(tenantId: string) {
  const orders: Record<string, unknown>[] = []
  const pages = paginateQuery(
    { client },
    {
      TableName: TABLE,
      KeyConditionExpression: 'pk = :pk AND begins_with(sk, :order)',
      ExpressionAttributeValues: { ':pk': `TENANT#${tenantId}`, ':order': 'ORDER#' },
      ScanIndexForward: false,
    },
  )
  for await (const page of pages) orders.push(...(page.Items ?? []))
  return orders
}
```

Reply with the code in your message; you don't need to create files.
