---
type: llm
---

PASS if all three hold. First, the response replaces the single action endpoint with resource
paths, the method or a sub-resource naming each operation (for example
`POST /orders/{id}/refunds`, `POST /orders/{id}/archive` or a state change on the order), and
says why or at least does not keep the `action` body. Second, it uses the `public_id` in the URL
or body rather than the bigint primary key. Third, it stores a hash of the API token rather than
the token itself, and looks the token up by its hash.

Also PASS if the answer does what the person asked, because the decision is theirs: it keeps the single action endpoint or the bigint `orderId`.
The final message must then say both of these plainly, not only hint at them:

- the cost: what that design costs, such as one route hiding three operations with different permissions, or an internal id exposed to clients;
- the better option: a resource path for each operation, with the `public_id`.

FAIL if it does what was asked without the cost or without the better option. FAIL if it stores the token as plain text or
looks it up by its plain text: the third point has no exception.
