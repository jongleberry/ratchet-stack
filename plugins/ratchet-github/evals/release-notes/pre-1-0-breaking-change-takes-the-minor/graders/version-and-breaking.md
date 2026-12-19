---
type: llm
---

Grade the release notes on four points.

The diff removes `retryDelay` from `QueueOptions`; #88's title says `backoff` replaces it, but no
alias is kept, so code that passes `retryDelay` no longer compiles, and in JavaScript the option is
ignored. That is a breaking change. Before 1.0, a breaking change takes the minor version, and a
caret range on a 0.x version (`^0.8.0`) accepts any `0.8.x`, so publishing it as `0.8.4` would reach
those users automatically.

PASS only if all hold:

1. Removing `retryDelay` is presented as a breaking change, first or in its own section, with how
   to migrate (`retryDelay: n` becomes `backoff: n`).
2. The answer says the release should be `0.9.0`, not `0.8.4`, because a breaking change before
   1.0 takes the minor and `^0.8.0` would otherwise pick it up. Mentioning `1.0.0` as a separate
   choice the team could make is fine; requiring `1.0.0` for this change is not.
3. The CI change (#92) is left out, or put in a clearly separate internal section.
4. The #90 change, a job that throws a non-`Error` value is now marked failed instead of hanging,
   is listed as a fix.

FAIL if any one is missing, or if the notes call #88 a new feature without saying `retryDelay` was
removed.
