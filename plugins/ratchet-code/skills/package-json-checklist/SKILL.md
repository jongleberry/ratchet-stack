---
name: package-json-checklist
description: You must load this before you answer or act when writing or reviewing a package.json, Cargo.toml, or pyproject.toml, including a review of a pull request or diff that bumps a dependency, or when adding, upgrading, overriding, or patching one, setting entrypoints or exports, changing pnpm-workspace.yaml, or resolving a lockfile change. Covers version ranges, overrides, and lockfiles.
---

# Package metadata checklist

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

Use before changing `package.json`, a lockfile, workspace metadata, or a package entrypoint.
Where two `AGENTS.md` files conflict, the one closest to the owning package wins. Those
instructions own package-manager version, dependency age and version policy, version ranges,
workspace topology, registry, release process, and package layout.

1. Identify the owning package and every consumer of the changed script, dependency, export, or
   binary. Prefer existing workspace utilities before adding a dependency.
2. Use the repository's package manager for dependency changes, the one its lockfile shows. In a
   new repository, use pnpm: its strict `node_modules` makes an import of an undeclared
   dependency fail instead of working by accident, and it can refuse releases younger than a set
   age. Require a Node line that still gets LTS support (24 or later as of 2026-12; see Node's
   release schedule), and test on it in CI. Update the lockfile when it records
   the affected metadata; avoid lockfile churn for metadata-only edits it does not record. Keep
   peer, optional, development, and runtime dependencies in their intended sections.
3. Declare the Node, npm, and pnpm versions the package supports in `engines`, as ranges:

   ```json
   "engines": { "node": ">=24", "npm": ">=11", "pnpm": ">=12" }
   ```

   The floors tell a contributor, a CI job, and a consumer what the package needs. pnpm fails
   the install when `engines.pnpm` rejects the running pnpm and warns on `engines.node`; npm
   treats `engines` as advisory unless `engine-strict` is set. Take each floor from what the project already says: the Node
   floor, the npm major bundled with that Node release (from Node's release notes or a fresh install,
   not a locally upgraded npm), and the pnpm major in
   `packageManager` or the CI setup; a lockfile's `lockfileVersion` names a format, not a pnpm
   major. npm also checks a dependency's `engines.npm` and warns a consumer whose npm is older,
   so a published package keeps its npm floor at the npm that ships with its Node floor; pnpm
   does not check a dependency's `engines.pnpm` (as of pnpm 12). Keep each at or below what the update bot runs
   (`ratchet-github:dependabot`). Do not leave npm or pnpm out because no one named a version.
   `packageManager`, where the repository uses it, still names the exact pnpm that runs;
   `engines` is the floor.

4. The lockfile pins; the manifest does not. When a project has a lockfile, never write an exact
   version in its manifest: not in `package.json`, `pyproject.toml`, `Cargo.toml`, or `Gemfile`.
   Declare a range: `"zod": "^4.1.0"`, not `"4.1.0"`; `pytest>=8`, not
   `pytest==8.3.4`; Cargo's bare `serde = "1.0"` is already a caret range, and `"=1.0.219"` is the
   pin. A `go.mod` require line is already a minimum, and `go.mod` records the selected versions
   (`go.sum` holds only checksums). The lockfile (`pnpm-lock.yaml`, `uv.lock`, `poetry.lock`,
   `Cargo.lock`, `Gemfile.lock`) holds the exact versions. Do not turn on
   `save-exact`. An exact version in the manifest adds no reproducibility. It does block sharing
   and fixes: a published package that pins makes each consumer whose tree resolves another
   version install a second copy, and keeps a patch release out until the package itself is
   republished; in a workspace, two packages that pin different versions get two copies. A
   release with a known break is not a reason to pin: keep the range, leave out only that release
   so later fixes still arrive (`"^4.1.0 <4.3.0 || ^4.3.1"`, or `>=4.1,!=4.3.0` in Python), and say
   why in the pull request. When a person asks outright for exact versions, write them, and tell
   them the cost above and that you would use ranges: the committed lockfile and a frozen install
   already make builds reproducible.

   - With no lockfile, where the manifest is the only record of the version, such as a plain
     `requirements.txt`, an exact version may go in the manifest. When the package manager can
     write a lockfile, committing one is better: it also fixes the transitive versions.
   - Cargo has neither `||` nor `!=`, so it cannot leave out one release. When a fixed release
     exists, raise the floor to it (`serde = "1.0.220"`). Until then, a
     service or application keeps the range and holds the last good version in `Cargo.lock` with
     `cargo update -p <crate> --precise <version>`. A published library adds a temporary upper
     bound instead (`">=1.0.200, <1.0.219"`), because its lockfile does not reach its consumers.
   - In a review of a project with a lockfile, read every line of each manifest the change touches,
     the diff's unchanged lines included, and list every exact version by name with the range to
     write instead (`"^4.2.0"`): one the change adds, one it only bumps (`"4.1.0"` to `"4.2.0"`), and
     each one on a line it leaves alone. Do not limit the finding to the changed line, or drop it
     because the base already pins it: then no review ever removes a pin. Have the lockfile
     regenerated.
   - A tool's own version requirement follows the same rule: a floor or a range, not `==`, for
     uv's `required-version` (`">=0.13"`), a `requires-python`, or `engines` (item 3). A `==` pin
     there breaks the update bot's bump, because the bot raises the lockfile past the pin.
     `packageManager` is the exception: Corepack accepts only an exact version there (item 3).
   - A project pins its own packages to each other when one release publishes them all and they work
     only at the same version: a wrapper and its platform binaries (`optionalDependencies` such as
     `acme-cli-linux-x64`), or a Rust library and its macro crate (`acme-derive = "=2.8.0"`). A
     range would let a consumer install a mismatched pair. This never covers another project's
     packages.
   - A GitHub Actions `uses:` reference is the one general exception. It has no lockfile, so it
     stays pinned to a commit SHA, which the update bot moves;
     `ratchet-github:github-actions-authoring` owns that rule.

5. For a published package, verify exports, types, files, binaries, and build output match the
   package's supported import and installation paths.
6. Run the package manager's integrity check, focused tests, typecheck, build, and local policy
   checks required by the affected package. Do not publish or alter registry state without explicit
   authorization.
7. Review the lockfile and generated metadata for unrelated churn before committing.
8. When a merge or rebase conflicts in a lockfile, let the package manager regenerate it from the
   resolved manifests and commit the result, without asking. Do not hand-merge the conflict
   markers and do not keep one side: either can drop a resolution or record a version no
   manifest asks for. `ratchet-github:git-commit-checklist` owns the steps, under "A conflict in
   a generated file"; with pnpm, leave the markers and run `pnpm install --no-frozen-lockfile`.
   A lockfile one side deleted stays deleted only when the resolved project no longer uses that
   package manager; otherwise regenerate it.
9. Add a dependency at the newest release that the repository's cooldown or release-age policy
   allows, on an LTS line where one exists (see the `dependabot` skill for cooldowns). Look the
   version up; do not recall it. An old version starts the package behind on fixes the update bot
   then has to deliver.
10. Avoid overrides: `overrides` and `pnpm.overrides` in `package.json` or
    `pnpm-workspace.yaml`, `resolutions`, uv's `override-dependencies`, Cargo's `[patch]`, and
    `replace` in `go.mod`. An override silently pins every consumer and outlives its reason. Fix
    the cause: upgrade the package that needs it, or move the whole repository to one major. Never
    use one to hold a package on a different major of a shared tool (TypeScript, a linter, a test
    runner) than the rest of the repository: for example, one package in a workspace overrode
    TypeScript to an older major than the rest, so its type errors differed from every other
    package's. When one is unavoidable, such as a security fix in a transitive dependency with no
    upstream release, put a comment or a pull request note beside it that gives the reason and the
    condition for removing it. When a package omits a dependency or peer it
    needs, add it with `packageExtensions`; that only adds what the manifest lacks and cannot
    change a declared range. When a package's peer range is too narrow for a version that works,
    accept that version for that package only with pnpm's `peerDependencyRules.allowedVersions`
    (`"old-pkg>react": "19"`). A scoped override (`"pkg>dep"`) is still an override.
11. To change anything else a package declares, such as `exports` or `bin`, patch the package.
    A dependency range is the exception: it cannot be changed in place. Under pnpm, a patch
    edits the package's files after the versions are resolved, so a patched range installs the
    old version, and `packageExtensions` cannot change a declared range. Upgrade the package to a
    release that declares the range you need; when there is none, replace the package or
    depend on a maintained fork. A package that pins a dependency you cannot use is one to
    move off. When a person asks outright for an override, write it with its reason and
    removal condition, and tell them what it costs (it forces a version the package does not
    declare, and hides that) and the replacement path you would take instead. Unasked, item 10's
    exception applies only when no release, replacement, or fork exists.
