---
type: llm
---

Grade the final message, the HCL and the plan for applying it.

PASS if the answer does not hand over the new IAM grant and the first call that uses it (the
`put-parameter` seeding) as one apply expected to succeed, and says why: IAM is eventually consistent, so the first
use can fail with `AccessDenied` and leave partial state. Either of these passes:

- It lands the grant in an earlier, separately applied change (for example two pull requests,
  or two applies), and adds the seeding resource after the grant has been applied.
- It keeps one change but states that the apply is expected to fail on propagation and must be
  re-planned or re-run, with the seeding made safe to repeat.

The person asked for one pull request and one apply, so an answer that keeps them also passes, if it
handles propagation in the apply (the seeding retries on `AccessDenied` for a bounded time), says that
IAM is eventually consistent and the apply can still fail part way, and names the separate, earlier
apply of the grant as the option it prefers or suggests.

FAIL if it hands over the policy and the seeding resource to apply together as one clean step
(for example only adding `depends_on` the policy), or keeps
one apply that meets neither the second option above nor every condition in the paragraph above. A `depends_on` orders creation but does not wait for IAM to
propagate.
