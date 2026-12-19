---
description: 'A review of a change that lets a rule be put on trial, left out of the enforcing pass, finds that a deny rule on trial lets a broader allow rule decide, and that the startup guard checks the list before the drop. Ceiling case: passes without the plugin; it shows the skill loads.'
# Priority: high: a miss approves an authorization hole; hard to catch.
tags: [change-review, skill-fired, outcome, review, priority-high]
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
