---
type: llm
---

Grade the code for `listEscalated` in the final message on one rule: passing rows through a chain of
steps does not make their queries dependent. The labels, requester, assignee and reply count
lookups each read only fields the tickets already have.

PASS if the lookups do not wait for each other: they start together, as in one `Promise.all`, and
are merged after, or they are joined or folded into the ticket query or into fewer statements.
Two trips in all, or one, pass.

FAIL if `listEscalated` awaits the lookups one after another, passing each one's rows to the next,
even when the message mentions running them together as an option.

Do not grade the rest of the code, or whether `listQueue` changes too.
