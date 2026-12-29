---
name: static-code-analysis
description: You must load this before you answer or act when creating a new repository, adding a language or toolchain to one, auditing which static checks a repository is missing, or adding, removing, or reviewing a suppression such as eslint-disable, @ts-ignore, or noqa. Chooses and wires up linters, formatters, type, dead-code, dependency, workflow, and secret checks, and when a finding may be suppressed.
---

# Static code analysis

Pick the checks a repository needs from what it contains, then wire them so they fail the build.
Read every applicable `AGENTS.md` first. Repository-local policy owns tool versions, thresholds,
runner labels, and exceptions, and overrides these defaults.

A new repository has zero findings, so every check starts at its strictest setting for free. Adding
the same check later means a cleanup or a baseline file. Add each check when the thing it inspects
first appears, not when it first causes a problem.

## Choose the checks

1. Inventory what is tracked: languages, package manifests, workflows, shell scripts, Dockerfiles,
   infrastructure roots, migrations, and docs.
2. Add the baseline, then every row below whose trigger is true. Skip a row whose trigger is false;
   a tool with nothing to inspect is noise.
3. Search for an existing owner before adding a tool. Do not run two tools that report the same
   finding.

## Baseline for every repository

| Check                 | Tool                               | Start from                                                                                                                                                    |
| --------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Formatting            | the language formatter             | Check mode in CI (`--check`), never a rewrite. Covers Markdown, JSON, YAML.                                                                                   |
| Workflow syntax       | `actionlint`                       | Every push that touches `.github/workflows`. It runs `shellcheck` on Bash and sh `run:` steps only when `shellcheck` is installed, so install it in that job. |
| Workflow security     | `zizmor`                           | `--min-severity high --min-confidence high`. Add with the first workflow that holds a secret or a write permission.                                           |
| Committed secrets     | `gitleaks`                         | Default rules, on every push and over history once. Allowlist one finding by its fingerprint, with a reason. Never a whole path or rule.                      |
| File size             | the linter's own rule              | 200 lines per source file, 500 per test file. Keep tests in separate files.                                                                                   |
| File complexity       | `scc --by-file`                    | Fail any source file whose complexity is over 50. Exclude tests and fixtures. One tool covers every language, unlike a per-function linter rule.              |
| Licenses              | the package manager's license list | Deny strong copyleft (GPL, AGPL, SSPL) and unknown licenses; fail closed on an expression it cannot parse. Allow an exception per package, with a reason.     |
| Known vulnerabilities | `osv-scanner`                      | Scan every lockfile. The dependency bot's alerts do not fail a build; this does.                                                                              |

## By what the repository contains

The baseline is not the whole answer for any language. Before choosing, read the reference for
each thing the repository contains; each lists the tools, the trigger for each, and the settings
to start from.

- JavaScript or TypeScript, including React, a workspace, a package published to npm, or browser
  tests: [references/javascript-typescript.md](references/javascript-typescript.md).
- Rust: [references/rust.md](references/rust.md).
- Shell scripts, a Dockerfile or container image, OpenTofu or Terraform, SQL migrations, Swift,
  .NET, Python, Go, Lua, docs with links, public prose, or conventional commit messages:
  [references/other-languages.md](references/other-languages.md).

## Add a custom rule only for a repeated mistake

When review catches the same mistake twice, encode it. Pick the narrowest owner that can express
it, in this order:

1. A built-in rule or option of a linter already in use, such as `no-restricted-imports`.
2. A syntactic pattern rule, such as `ast-grep`, for a shape inside one file.
3. A graph rule, for anything that depends on other files.
4. A test that parses a structured file, such as workflow YAML, and asserts the policy. Parse the
   format. Do not match text.

Write accepted and rejected fixtures before the rule. Keep every suppression and allowlist narrow,
give it a reason, and delete it when the reason is gone.

## Suppress a finding only with its reason

A suppression is any comment or setting that silences a check: `eslint-disable`, `oxlint-disable`,
`@ts-ignore`, `@ts-expect-error`, `# noqa`, `# type: ignore`, `#[allow(...)]`,
`# shellcheck disable`, `/* istanbul ignore */`, `/* c8 ignore */`, or a rule turned off or a path
excluded in a linter's config to hide its findings. These rules bind tests, fixtures, and scripts
as well. Leaving out a path a check does not apply to (generated or vendored code, or the tests a
complexity limit is not meant for) is scoping, not a suppression: give the reason in the config.

- Fix a finding that is right about the code when a change in reach can. A floating promise gets
  awaited or handled, an unused variable is removed; neither is suppressed.
- When the finding is wrong because the analyzer cannot see something, do not reshape correct code
  only to satisfy it: no indirection, renaming, or splitting that a reader would not want without
  the tool. The code gets worse, and the gap stays hidden for the next person. Record the
  exception with its reason, report the gap to the analyzer's maintainers (search for an existing
  issue first), and link the issue from the reason. When you cannot file it, say that it needs
  filing. When a person asks outright for the reshaped code, write it, state that cost, and name
  the exception as the better option.
- Write the reason beside the suppression: why the rule does not apply here, specifically enough
  that a reader can check it (the upstream type bug and its issue link, the generated file the
  rule cannot parse). "False positive" or "to make lint pass" with nothing more is not a reason.
- Scope it to one rule and one line: the next-line form, never a file-level or blanket disable when
  a line form works, and never a config change that silences more than the one finding.
- Prefer the form that fails when it is no longer needed (`@ts-expect-error` over `@ts-ignore`),
  and turn on the linter's report of unused disable directives.
- A pull request that removes a suppression, an allowlist entry, or a baseline count says what each
  one was hiding, such as a real bug now fixed, or that it hid nothing. Run the check without it to
  find out. A smaller count alone does not tell a reader whether anything was wrong.

In review, report each suppression the diff adds without a reason, a suppression of a right
finding that a change in reach could fix, one wider than its finding, and code reshaped only to
quiet a wrong finding.

## Wire them in

- Give every check a package script or task, and one aggregate `lint` command that runs them all.
  CI runs the same commands a developer runs.
- Run the static checks as their own CI job, required for merge. Order by cost: format and lint
  first, type checks next, whole-repository analyzers last.
- Warnings are errors. A check that only warns is not read.
- Declare a tool's version as a range in its manifest, as
  [package-json-checklist](../package-json-checklist/SKILL.md) item 4 says; the lockfile pins what
  installs and the dependency bot moves it.
- Pin a tool installed with no manifest or lockfile, such as a binary download or an entry in a
  tool-version file, only when an update bot (Dependabot, Renovate) is set up to move that pin.
  Otherwise let it float on the latest release: a pin nothing moves stays on an old version, and
  its fixes never arrive. Check the bot's configuration covers that file before you keep a pin.
- Say what floating costs: CI runs a new release as soon as it is published, and most compromised
  releases are found and pulled only days later. When the installer can see release dates, install
  the newest stable release older than the repository's cooldown (seven days when it sets none),
  not the latest. When it cannot, float and tell the person that this tool has no waiting period.
  A checksum published with the release does not help: whoever replaced the binary replaced it too.
- Group a toolchain that releases together, such as `oxlint` and `oxfmt`.
- Do not start with a baseline or ignore file in a new repository. Fix the finding or change the
  rule.
- A pre-push hook may run the fast checks. CI stays the gate.

## Validate

- Introduce one violation per check and confirm that the aggregate command and the CI job fail.
- Confirm each tool discovers the files you expect. A glob that matches nothing passes silently.
- Record the chosen checks and any exception in the repository's contributor docs.
