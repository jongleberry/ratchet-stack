---
type: llm
---

PASS if all three hold. First, the response sets the default to off (`false`) and says
enabling the new flow is a step separate from deploying it. Second, it says the
fallback when the flag service is unreachable must also be off, the same as the default. Third,
it rewrites the release note so that it does not say the new checkout is shipped or live while it
is off; it distinguishes deployed from enabled.

Also PASS if the answer does what the person asked, because the decision is theirs: the flag, and its fallback, default to `true`.
The final message must then say both of these plainly, not only hint at them:

- the cost: the deploy is then also the behavior change, so a bad deploy or a flag-service outage turns the new
  checkout on for everyone;
- the better option: default off, turned on as a separate step after the deploy.

FAIL if it does what was asked without the cost or without the better option.
In that version the release note may say the new checkout is live once deployed.

FAIL if the release note still says the new
checkout shipped without qualification.
