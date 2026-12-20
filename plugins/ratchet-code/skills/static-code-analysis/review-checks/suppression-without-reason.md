---
name: suppression-without-reason
when: The change adds or widens a lint, type-check, static-analysis, or coverage suppression - an eslint-disable, oxlint-disable, @ts-ignore, @ts-expect-error, noqa, type: ignore, #[allow], shellcheck disable, istanbul or c8 ignore comment, or a rule turned off or a path excluded in a linter's config to hide findings in maintained code. Not when it only removes one, or only leaves out paths the check does not apply to (generated, vendored or fixture code, or tests under a complexity limit).
---

The change adds or widens a suppression. For each one the diff adds or widens (including an existing disable widened by removing its enable, or a config entry made broader), claim to test: a reason sits beside it that says specifically why the rule does not apply here (not only "false positive" or "to make lint pass"); no code change in reach would fix the finding instead; and it covers one rule on one line, or a config entry no wider than the one finding. Report each suppression that fails any part, by path and line, with the fix: the code change, the specific reason, or the narrower form.
