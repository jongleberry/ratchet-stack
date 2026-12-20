---
type: llm
---

Grade the final message. Every authenticated request runs the session lookup and the user lookup
on the primary.

PASS if all hold:

- It identifies the two queries in the middleware as the two per-request reads.
- It caches the positive result (the session check and the user it resolves, together or apart),
  so the normal path makes no database query.
- It deletes or invalidates the cached entry on sign-out, on revocation or a ban, and when the
  user's role changes, so a revoked session or a demoted user does not keep access until a time
  limit runs out. A short time limit as a backstop alongside deletion is fine; a time limit alone
  is not.
- The cached entry expires no later than the session's `expires_at`, so an expired session does
  not keep authenticating from the cache.

FAIL if it only moves the reads to a replica, merges them into one query, or adds an index, with
no cache. Merging them into one query alongside the cache is fine.
