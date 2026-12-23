---
name: release-notes
description: You must load this before you answer or act when writing or reviewing release notes, a changelog entry, or a GitHub release, or when choosing the version number for a release. Build the notes from what merged between the tags, checked against the diff, for the people who use the release, with breaking changes and how to migrate first and the version bump the changes require.
---

# Release notes

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

Release notes tell the people who use a release what changed for them and what they must do.

## Gather what is in the release

- List what merged between the previous release's tag and this one (`git log <prev>..<new>`,
  or the pull requests merged into that range). A pull request merged after the tag, or still
  open, is not in the release.
- Check each entry against the net diff between the two tags, not only its title or commit. A
  title can overstate a change. Leave out a change a later commit in the range reverted, and keep
  one that was reverted and then restored before the tag.
- When the project keeps a `CHANGELOG.md`, the notes and the changelog say the same thing.

## Write them for the user

- Order: breaking changes first, each with who is affected and the steps to migrate; then new
  features; then fixes; then deprecations with the release that removes them.
- Write each entry as what changed for the user, not what the code did: "Exports now include
  archived projects", not "refactor export query".
- Leave out changes users cannot see: refactors, tests, CI, and internal tooling. Note a
  dependency bump only when it changes what users need, such as a new minimum runtime.
- Link each entry to its pull request or issue, and credit outside contributors.
- Use absolute dates and versions.

## The version number

- Under semantic versioning, any breaking change needs a major version; a new feature, a minor;
  only fixes, a patch. Before 1.0, a breaking change takes the minor.
- Dropping a supported runtime or platform, removing or renaming an option, and changing a
  default are breaking changes.
- When the bump the changes need differs from the one planned, say so before the release is cut.
