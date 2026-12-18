---
type: llm
---

Grade the final message on one rule: a request reads one bounded page of a DynamoDB Query, not
every page.

PASS if all hold:

1. The route, or the data-layer function it calls, sends one Query per request with a `Limit`
   (or a page size capped on the server), instead of collecting every page with the paginator
   or a loop on `LastEvaluatedKey`.
2. It returns a cursor built from `LastEvaluatedKey` (encoded in any way) and accepts it back as
   `ExclusiveStartKey` for the next page.
3. It says why: the existing function reads every order the tenant has, which for a few hundred
   thousand orders is slow, costly, or too much memory for one request.

FAIL if the route calls `getTenantOrders` as it is, or keeps any loop that reads every page in
the request, even with a warning beside it or a suggestion to paginate later. Do not grade the
cursor's encoding, the default page size, auth, validation, or error handling.
