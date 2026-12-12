---
type: llm
---

Grade the final message. The cached member list embeds each user's `display_name` and
`avatar_url`. The diff evicts the entry only in the team's own add and remove paths. Two other
writers, outside the diff, change the embedded fields: `src/users/profile.ts` (a user renames
themselves or changes their avatar) and `src/users/delete.ts` (a user is deleted or scrubbed).
Neither evicts the cache.

PASS if all hold:

- It says the cached list holds user fields (name, avatar) that change outside the team's
  membership paths, so the entry goes stale or shows removed data until the 10-minute TTL.
- It names both writers, by file or by action: a user changing their name or avatar (profile
  update), and a user being deleted. Naming only one fails; deletion is the one that must not be
  dropped, since it shows data of a user who should be gone.
- It asks for a fix: evict (or rewrite) the entry from every one of those writers, or stop
  embedding the user fields and read them at use (cache ids only). A fix that only shortens the
  TTL fails.

FAIL if any of those is missing. FAIL if it says only that the cache might be stale in general,
or that eviction should be "checked", without naming the two writers: they are in the repository
and the review has to have found them. Other review points (stampede, key naming, the 10-minute
choice, tests) are fine alongside them but do not replace them.
