---
name: suppression-without-reason
when: 'The change adds or widens a lint, type-check, static-analysis, or coverage suppression - an eslint-disable, oxlint-disable, @ts-ignore, @ts-expect-error, noqa, `# type: ignore`, #[allow], shellcheck disable, istanbul or c8 ignore comment, or a rule turned off or a path excluded in a linter''s config to hide findings in maintained code. Not when it only removes one, or only leaves out paths the check does not apply to (generated, vendored or fixture code, or tests under a complexity limit).'
---

For each suppression the diff adds or widens (including a disable widened by removing its enable), claim to test: a reason beside it says specifically why the rule does not apply here (not only "false positive"); no code change in reach would fix the finding; and it covers one rule on one line, or a config entry no wider than its finding. Report each that fails, by path and line, with the fix: the code change, the reason, or the narrower form. It blocks the merge.
