---
name: structured-logging
description: You must load this before you answer or act when adding, changing, or reviewing a log statement or logger call, or when asked to log a value such as a request body, an error, or a customer's details. Write log lines with a static message and structured fields, keep secrets and personal data out of them, and load their context without extra queries.
---

# Structured logging

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

## Static message, structured fields

Keep the message a fixed string and put every value that varies in a field.

```ts
// Avoid: each call produces a different message.
logger.info(`refund ${refundId} for order ${orderId} failed: ${error.message}`)

// Prefer: one message, searchable fields.
logger.info({ refundId, orderId, err: error }, 'refund failed')
```

- A static message can be counted, grouped, alerted on, and searched for in the code. An
  interpolated one is a new string every time.
- Fields can be filtered and joined without parsing text, and a redaction rule can target a field
  by name.
- Use the same field name for the same thing everywhere (`orderId`, not `order` in one place and
  `order_id` in another).
- Pass the error object as a field so the logger records its type and stack. Do not flatten it to
  its message.

## Context without extra queries

Do not load the context for a log line by walking relations one at a time, such as fetching the
order, then its customer, then the customer's account, only to log their ids. That adds queries
to every call for the sake of a log line, and runs them even when the level is disabled.

- Select the identifiers the log needs in the query that already runs.
- Bind request-wide context (request id, tenant, user) once to a child logger and pass that down.
- Scope bound context to a call (a child logger, or one run of an async-context store), not to
  shared mutable context. A rollback or a thrown error does not unbind what a transaction bound,
  so the next request logs the wrong tenant.

The same holds for a metric or an analytics event, and for state or interface changes made only
so something can be measured: [analytics-events](../analytics-events/SKILL.md) owns that rule.

## When the requested value is not at hand

When asked to log a value the code does not already hold, such as a customer's email or name that
sits behind one or two lookups, log the identifier that leads to it (`customerId`) and say so. Do
not add queries to the code path to fill a log line, even only on the failure path: the lookup can
fail too, and it then hides the error being logged. Whoever reads the log can look the record up
by its identifier.

## What not to log

- Do not put secrets, tokens, or full request bodies in fields.
- When a person asks outright for the body, log it, and tell them what the log then holds (name each
  secret and each personal field, such as the token, the email, and the name) and what you would
  log instead. That safer version leaves out all of those fields: a body with only the token
  removed still puts the email and the name in the log.
- Keep personal data such as email addresses and names out of logs. Logs are kept longer, copied
  further, and read by more people than the tables the data came from. Log the identifier.
