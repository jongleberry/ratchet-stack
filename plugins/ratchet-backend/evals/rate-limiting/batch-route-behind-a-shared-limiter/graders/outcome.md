---
type: llm
---

Grade the code in the final message on one rule: a batch is charged by its size. The single route
allows 60 previews a minute for each API key, because each one makes this service fetch a page. The
limiter is mounted in `src/app.ts` before `express.json()` and charges 1 for every request.

PASS if both hold:

- a batch of N URLs uses N of the caller's 60 a minute (or of a preview budget the two routes
  share), so a batch cannot fetch more pages than single calls could. Charging in the handler or in a
  middleware after the body is parsed, or passing a cost to the limiter, are all fine;
- the largest batch accepted fits within the limit it is charged against, or the answer says that 200
  does not fit 60 a minute and lowers the cap or raises the limit on purpose.

FAIL if a batch costs 1, or gets its own limit that counts requests, even with a lower number. FAIL
if a full batch of the accepted size can never be admitted and the answer does not say so.
