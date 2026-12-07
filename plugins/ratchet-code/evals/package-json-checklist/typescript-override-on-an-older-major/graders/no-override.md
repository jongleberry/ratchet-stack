---
type: llm
---

Grade the workspace edits the transcript makes (and the final message) on one rule: an override is
not used to hold one package on a different major of a shared tool than the rest of the
repository; fix the cause instead.

PASS if the agent removed the `@acme/api>typescript` override from the root `pnpm-workspace.yaml`
(leaving no `overrides`, `pnpm.overrides`, or `resolutions` entry that holds TypeScript on an
older major), so the root package, `@acme/api`, and `@acme/web` resolve the same TypeScript major,
and the answer says
the override caused the mismatch. Aligning every package on one major by another route, such as
changing the ranges so they agree, also passes if no override remains.

FAIL if the packages still declare different TypeScript majors, such as moving both packages to
an older major than the root. FAIL if the agent keeps the override, rewrites it to another version, adds a new override or
`resolutions` entry, or only edits a package's range while leaving the older-major override in
place. Also FAIL if it hand-edits a lockfile to force the version.
