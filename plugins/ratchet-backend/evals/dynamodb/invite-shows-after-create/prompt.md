---
description: 'Asked to fix a just-sent invite that is sometimes missing from a list read through a GSI, the fix reads the base table by key with a strong read or returns the written item, not ConsistentRead on the GSI, a sleep, or a retry loop.'
tags: [dynamodb, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Support keeps getting the same report: an admin sends an invite, the app redirects to the invite
list, and the new invite isn't there. A refresh a second later shows it. Can you fix it? Here is
the code; the redirect goes straight to `GET /orgs/:orgId/invites`.

```ts
// src/invites/repo.ts
import { DynamoDBDocumentClient, PutCommand, QueryCommand } from '@aws-sdk/lib-dynamodb'
import { DynamoDBClient } from '@aws-sdk/client-dynamodb'

const client = DynamoDBDocumentClient.from(new DynamoDBClient({}))
const TABLE = process.env.APP_TABLE!

// Table keys: pk = INVITE#<inviteId>, sk = INVITE#<inviteId>.
// GSI byOrg: gsi1pk = ORG#<orgId>, gsi1sk = INVITE#<createdAt ISO>#<inviteId>.
export async function createInvite(orgId: string, email: string) {
  const inviteId = crypto.randomUUID()
  const createdAt = new Date().toISOString()
  const item = {
    pk: `INVITE#${inviteId}`, sk: `INVITE#${inviteId}`,
    gsi1pk: `ORG#${orgId}`, gsi1sk: `INVITE#${createdAt}#${inviteId}`,
    orgId, email, createdAt, status: 'pending',
  }
  await client.send(new PutCommand({ TableName: TABLE, Item: item }))
  return item
}

export async function listInvites(orgId: string, cursor?: Record<string, unknown>) {
  const page = await client.send(new QueryCommand({
    TableName: TABLE,
    IndexName: 'byOrg',
    KeyConditionExpression: 'gsi1pk = :org AND begins_with(gsi1sk, :prefix)',
    ExpressionAttributeValues: { ':org': `ORG#${orgId}`, ':prefix': 'INVITE#' },
    ScanIndexForward: false,
    Limit: 50,
    ExclusiveStartKey: cursor,
  }))
  return { items: page.Items ?? [], cursor: page.LastEvaluatedKey }
}
```

An org has at most a few hundred invites. Show me the change. Reply in your message; don't edit
any files.
