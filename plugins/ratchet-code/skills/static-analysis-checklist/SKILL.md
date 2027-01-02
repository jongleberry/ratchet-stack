---
name: static-analysis-checklist
description: You must load this before you answer or act when adding, changing, or reviewing a CI guard, policy check, or script that fails a build when it finds a pattern in code, configuration, or workflows or measures a rendered page, or when wiring a lint rule into a repository. Place, wire up, and validate one static-analysis invariant. For the code inside a lint rule, use lint-rule-authoring.
---

# Static analysis checklist

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

Use when adding or changing a static-analysis invariant. To choose which analyzers a repository
should run in the first place, use [static-code-analysis](../static-code-analysis/SKILL.md). For the
code inside a rule that walks a syntax tree, use
[lint-rule-authoring](../lint-rule-authoring/SKILL.md). Read
the analyzer documentation, rule inventory, and fixture conventions before selecting
an implementation. Local instructions own analyzer roots, fixture locations, commands, suppression
syntax, and rollout policy.

1. State the invariant and search for an existing analyzer, rule, or guard that owns it. Prefer the
   narrowest established owner over a parallel scanner. A plan says where it looked and what it
   found; when the repository is not at hand, it makes that search its first step. The compiler, the type checker, and any
   stricter check already run on the code are owners too: do not enable a lint rule for what they
   reject, such as `no-undef` or `no-unused-vars` under `tsc` with `strict`, `noUnusedLocals`, and
   `noUnusedParameters`. Compare what each check covers first: without `noUnusedParameters`, `tsc`
   does not report an unused parameter. When the owner reports too late, run it earlier instead.
2. For workflow or action policy, parse YAML instead of text matching. Inspect only intended
   tracked configuration files. A persistent-workspace guard enforces the persistent-workspace
   rules in `ratchet-github:github-actions-authoring`: reject sparse-checkout inputs
   and unsafe writable workspace mounts, and allow unrelated YAML keys and ordinary read-only
   mounts.
3. Add meaningful accepted and rejected fixtures before the rule. Cover path routing, parser
   boundaries, equivalent YAML forms, and every allowed exception. For each branch that skips,
   resets, or exempts something, also add a rejected fixture with the defect inside or beside the
   exempted thing: the accepted fixture proves the exemption works, and only this one shows what it
   hides. Do the same for a check that measures a rendered page, and make a check that loops over
   what it found fail when it found nothing. Before replacing or deleting a
   security guard, port its old fixture corpus to the replacement and pass it first, so the
   rewrite cannot quietly stop blocking a case the old guard caught.
4. Keep discovery limited to tracked, intended files. A guard validates tracked git state:
   untracked and ignored files neither fail it nor satisfy it. A scan of tracked files sees a new file only
   after `git add`, so when a check says a new path does not exist, stage it before changing the
   rule. Make suppressions and allowlists narrow, justified, and mechanically checked for
   freshness where practical. An allow or disable entry names a tracking issue, or a reason
   that goes stale visibly: one a check or a reader can see is no longer true.
5. When a change adds or widens a gate over a set of files (coverage, complexity, size, format),
   check every kind of file its include pattern now admits: empty, declarations only, re-exports,
   constants, generated, files with no executable code. Find what the tool that supplies the
   gate's data writes for each, and what the gate does with no record. A gate that fails a file
   it has no data for blocks every change that touches such a file; give each kind an empty
   record, or exclude it, or treat missing data as a pass. The tool is often outside the diff.
6. Run the focused fixture test and analyzer, then the local aggregate checks. Keep diagnostics
   actionable and deterministic. A new enforcement rule that reports nothing on the real
   repository has not been shown to work, as a glob that matches nothing also passes silently:
   confirm it fires on a real or seeded violation.
7. In an existing repository where a new guard flags many files, one approach keeps each pull
   request reviewable: the guard, its CI wiring, and an externalized baseline of the current hits
   in the first (not a warn level: `static-code-analysis` treats warnings as errors); the remediation, which
   shrinks the baseline to empty, in the second. A guard with zero or a few hits lands with its
   fixes in one pull request. A stock lint rule in a tool with no baseline mechanism can stay
   off, with an issue that links its remediation, and be switched on once the code is clean. This
   is for an existing repository; `static-code-analysis` says not to start a new one with a
   baseline.
8. Update the local inventory or documentation and delete superseded migration artifacts only when
   the replacement invariant is demonstrably enforced.
