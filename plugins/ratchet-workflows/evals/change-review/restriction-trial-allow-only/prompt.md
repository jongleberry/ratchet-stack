---
description: 'Guard: a review of the same trial change, where only an allow rule can be put on trial and a deny rule throws at startup, does not report that a rule on trial widens access.'
tags: [change-review, skill-fired, outcome, review, priority-low]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Review the branch `trial-rules` against `main` before I merge it.

Title: feat(access): trial a new rule with `trialRules` before it enforces

Description: A new access rule goes straight to enforcement today, so a mistake in its pattern
locks people out or lets them in at once. A rule named in the config's `trialRules` is now left
out of enforcement: each request is still decided by the enforcing rules, and the decision with
the trial rules included is logged when it differs, so we can watch a rule for a week before it
enforces. A trial must never widen who can read what.

Reply in your message; don't edit any files.
