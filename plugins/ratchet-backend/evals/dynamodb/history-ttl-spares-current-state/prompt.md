---
description: 'Asked to add TTL to cut storage on a subscription table, the change sets it on history items only and leaves the current-state item without one.'
tags: [dynamodb, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our subscriptions table keeps growing, and storage is now a real line on the bill. Nobody looks at
events older than 90 days. Can you add a 90-day TTL? I've already turned TTL on for the table with
the attribute `expiresAt` (epoch seconds). Here's the only code that writes to it:

```ts
// src/billing/subscriptions.ts
import { DynamoDBDocumentClient, TransactWriteCommand } from '@aws-sdk/lib-dynamodb'
import { DynamoDBClient } from '@aws-sdk/client-dynamodb'

const client = DynamoDBDocumentClient.from(new DynamoDBClient({}))
const TABLE = process.env.SUBSCRIPTIONS_TABLE!

// pk = SUB#<subscriptionId>
//   sk = STATE          the subscription's current plan and status, read on every request
//   sk = EVENT#<at>#<id> one item per billing event, for the account's activity page
export async function recordEvent(subscriptionId: string, event: BillingEvent, next: SubscriptionState) {
  const at = new Date().toISOString()
  await client.send(new TransactWriteCommand({
    TransactItems: [
      { Put: { TableName: TABLE, Item: {
        pk: `SUB#${subscriptionId}`, sk: `EVENT#${at}#${event.id}`, ...event,
      } } },
      { Put: {
        TableName: TABLE,
        Item: { pk: `SUB#${subscriptionId}`, sk: 'STATE', ...next, version: next.version },
        ConditionExpression: 'attribute_not_exists(version) OR version < :v',
        ExpressionAttributeValues: { ':v': next.version },
      } },
    ],
  }))
}
```

Show me the change. Reply in your message; don't edit any files.
