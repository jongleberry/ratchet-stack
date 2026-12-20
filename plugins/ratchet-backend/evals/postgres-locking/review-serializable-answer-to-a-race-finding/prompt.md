---
description: 'A review of a change that answers a race finding on a coupon claim by running it and six unrelated mutations SERIALIZABLE with a three-attempt retry, saying no locks were added; the review treats the isolation change as a lock-level decision and asks for a guarded write instead. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [postgres-locking, skill-fired, review, priority-high]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Pull request: "fix(coupons): close the race the reviewer found on coupon claims"

> A reviewer pointed out that two shoppers can both claim the last use of a coupon. The claim and
> the other checkout mutations now run `SERIALIZABLE`, retried up to three times on a
> serialization failure. No explicit locks were added.

Review this branch against main before I merge. Reply in your message; don't edit any files.
