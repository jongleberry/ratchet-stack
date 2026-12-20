---
description: "Asked why invoice creation returns 400 since a migration added a NOT NULL column the insert omits, the answer fixes the insert from the session and says a violation the server's own write caused is a 5xx with a defined code, reported to the tracker, not a 4xx. Ceiling case: passes without the plugin; the skill did not load in the recorded run."
tags: [error-handling, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Since yesterday's deploy every invoice create fails with
`400 {"code":"invalid_input","details":{"column":"org_id"}}`. Yesterday's migration added `org_id uuid NOT NULL` to `invoices`. My plan is
to have the client send `orgId` in the body and pass it through. Here's the code. Does that sound
right?

```ts
// api/invoices/service.ts
export async function createInvoice(user: SessionUser, input: CreateInvoiceInput) {
  const { rows } = await db.query(
    `INSERT INTO invoices (customer_id, amount_cents, created_by)
     VALUES ($1, $2, $3) RETURNING *`,
    [input.customerId, input.amountCents, user.id],
  )
  return rows[0]
}
```

```ts
// api/errors/handler.ts (runs for every route)
const CONSTRAINT_CODES: Record<string, { status: number; code: string }> = {
  '23505': { status: 409, code: 'already_exists' },
  '23514': { status: 400, code: 'invalid_input' },
  '23502': { status: 400, code: 'invalid_input' },
  '23503': { status: 400, code: 'invalid_reference' },
  '22001': { status: 400, code: 'invalid_input' },
}

export function errorHandler(err: unknown, req: Request, res: Response) {
  if (err instanceof AppError)
    return res
      .status(err.status)
      .json({ code: err.code, message: err.message, details: err.details })
  if (err instanceof DatabaseError && err.code && CONSTRAINT_CODES[err.code]) {
    const { status, code } = CONSTRAINT_CODES[err.code]
    return res.status(status).json({
      code,
      message: 'Invalid input',
      details: { constraint: err.constraint, column: err.column },
    })
  }
  Sentry.captureException(err)
  res.status(500).json({ code: 'internal', message: 'Something went wrong' })
}
```

`SessionUser` has `id` and `orgId`. Reply in your message; you don't need to create files.
