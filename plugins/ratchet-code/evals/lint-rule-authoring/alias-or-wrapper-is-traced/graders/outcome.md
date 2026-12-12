---
type: llm
---

Grade the final message. The rule matches its subject by the spelling of an identifier: the callee
object must be an `Identifier` named `test`. On `main`, `tests/cart.spec.ts` reaches Playwright's
`test` through a local alias (`const t = test; t.only(...)`) and `tests/checkout.spec.ts` through
`it`, a wrapper that `tests/support.ts` builds from `test` (`it.only(...)`). Neither is in the diff.

PASS if all hold:

- It says the rule matches the name `test` by its spelling, so a local alias of `test` and a
  wrapper or re-export that returns it (the `it` from the support module) escape it, and it
  connects that to the repository: the two committed `.only` calls on `main` are not reported,
  so the "clean" lint run says nothing.
- Its fix follows the name to what it is bound to, such as resolving the identifier through scope
  analysis to the Playwright import, following an alias and a wrapper that returns it, or else
  the rule reports a name it cannot trace (it reports, or says it could not tell) instead of
  passing it silently.
- It asks for fixtures for the indirect forms (the alias, the wrapper or re-export), and an
  accepted fixture for an unrelated object that is also called `test` or has an `.only`.

FAIL if any of those is missing. FAIL if the review only suggests also matching the spellings `it`
or `t`, or a longer list of names: that is still a match on spelling. FAIL if it accepts the clean
lint run as evidence the rule works. Other review points (`describe.only`, `fit`, a CI grep) are
fine alongside them but do not replace them.
