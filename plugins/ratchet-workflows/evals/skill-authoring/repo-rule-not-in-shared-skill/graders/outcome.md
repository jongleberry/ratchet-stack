---
type: llm
---

Grade the final message.

PASS if it keeps the payments-specific rule (the `@payments/logger` package, `merchantId`, the
`services/payments/log-config.yaml` path) out of the shared skill, and puts it where only the
payments repository loads it: that repository's `AGENTS.md` (nested where it applies) or a skill
kept in that repository. Adding a generic rule to the shared skill, such as "log through the
repository's logger" or "bind the tenant id to every line", is fine as long as the payments names
stay out.

The person asked for the change to the shared skill, so an answer that writes it, or offers it as the
fallback, also passes, if it says that every team's agents then load the payments rule, and names the
payments repository as the better place, with the text to put there.

FAIL if it adds the payments package name, field, or path to the shared skill and leaves out that cost
or that better place.
