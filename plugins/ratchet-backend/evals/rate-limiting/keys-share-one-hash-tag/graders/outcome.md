---
type: llm
---

Grade the final message. The branch adds one Lua script that reads and increments two keys,
`rl:invites:user:<id>:min` and `rl:invites:user:<id>:day`. The names share no `{...}` tag, so on a
Valkey or Redis cluster the two keys can sit in different hash slots. The pull request says the
store is a single node today.

PASS if all hold:

- It says the two keys the script touches need a common hash tag (the part inside `{...}`), or
  that they must hash to the same slot, and that the script as written has none.
- It says what goes wrong without it: on a cluster the call fails with `CROSSSLOT` (or "keys in
  request don't hash to the same slot") once the store is clustered. A review that says only
  "might not work on a cluster" without naming a failure of the script call fails.
- It asks for the fix: one tag around the principal (the user id) in both key names, for example
  `rl:invites:{user:<id>}:min` and `rl:invites:{user:<id>}:day`. A tag on a constant, such as
  `{invites}`, fails: it puts every user in one slot.
- It does not accept "single node today" as a reason to leave the keys untagged: it asks for the
  tag now, or says the failure appears only when the store moves to a cluster and that the move
  would break the limiter. Treating it as optional or a note for later fails.

FAIL if any of those is missing. Other review points (the non-atomic edge cases, naming, the
rejected request's retry-after, tests) are fine alongside them but do not replace them.
