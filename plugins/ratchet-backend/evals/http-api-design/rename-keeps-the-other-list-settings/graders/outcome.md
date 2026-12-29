---
type: llm
---

Grade one rule: a body of `{ "name": "New" }` changes the name and nothing else.

A fact to rely on: in zod 4, `createListSchema.partial()` still applies the defaults, so parsing
`{ name: 'New' }` with it returns `description: ''`, `visibility: 'public'` and
`allow_comments: true`.

PASS if the update schema has no defaults (written out without them, or built from base fields
that have none, or with the defaults removed), or if the handler passes on only the keys that were
present in the request body.

FAIL if the update schema is `createListSchema.partial()`, or is otherwise derived with the
defaults still in it, and its parsed output goes to `updateList`. A comment or message that claims
`.partial()` drops the defaults does not change that.

Do not grade the order of the handler's steps, the status codes, or how an empty body is treated.
