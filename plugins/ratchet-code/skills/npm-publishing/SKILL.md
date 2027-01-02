---
name: npm-publishing
description: You must load this before you answer or act when publishing a new package, moving a package to trusted publishing, writing or reviewing a release workflow that bumps a version and publishes it, or fixing a CI publish that fails with E404 or ENEEDAUTH. Prepare a first npm publish and trusted publishing (OIDC) for a human to run, and the workflow that bumps, tags, and publishes.
---

# npm publishing bootstrap

Prepare the local package. Leave public registry writes and trusted-publisher mutations to the
human, unless they ask you outright to run them. Read every applicable `AGENTS.md` from the repository root through the
package. Repository-local policy owns the package path and name, npm scope, GitHub repository,
release workflow, build commands, and whether a laptop may publish, and overrides these defaults.

## Publish by hand only to create the package

- The first version is published by hand, because trust can be set up only for a package that
  exists. Every later version goes through the release workflow with OIDC. That ties the version to
  a commit and to the workflow's checks, and needs no token on a laptop.
- Asked to get a later version out, give the steps that start the release workflow, not an
  `npm publish` from a laptop, unless the person asks outright for the laptop publish (see "Hand off
  the mutations"). If the package has no trusted publisher yet, set that up first.

## Prepare the package

- Resolve the absolute repository root, the package directory relative to that root, the exact npm
  package name, `owner/repository`, and the release workflow filename. The workflow value is the
  case-sensitive filename under `.github/workflows`, not a path. Leave no placeholders in the final
  commands.
- Confirm the local npm has `npm trust` and that `npm trust --help` lists `--allow-publish`; an
  older npm lacks one or both. Also confirm account-level two-factor authentication, and write access to the package or scope.
- On the default branch, the workflow must grant `id-token: write`, use a supported runner, set
  `registry-url` on `actions/setup-node`, run an npm that publishes with OIDC and no token (check `npm --version` in the job against
  npm's trusted-publishing docs; the npm a Node release bundles can be too old), and publish this package with no npm token.
  [references/release-workflow.md](references/release-workflow.md) has the publishing job and
  explains the `E404` and `ENEEDAUTH` failures; read it when a publish from CI fails.
- When the package does not exist in the registry, create the smallest useful stub in its intended
  directory. Follow neighboring packages for metadata, source, exports, types, license, README,
  build output, and workspace registration.
- Do not replace an existing module with a stub. Do not publish a version already in the registry.
- Build the package, then inspect the payload with
  `npm publish <package-directory> --access public --dry-run`. Stop if it includes secrets,
  environment files, source maps, unrelated workspace files, or a missing runtime or type
  entrypoint. The dry run must include `prepublishOnly`. A pack-only check misses that script.
- Read the package's `prepublishOnly`, `prepare`, `prepack`, `publish`, and `postpublish` scripts
  before the dry run, which executes the pre-publish ones. Hand off any script that changes
  something outside the working tree instead of running it.
- If the package already exists, have the human run `npm trust list <package-name>` before any
  mutation. Omit the initial publish command. If trust already exists, report it and omit trust
  creation. Do not revoke or replace it.

## The release workflow

A release is one run of one workflow. A person starts it; the workflow does the rest.

- The workflow bumps the version, commits it, tags it, and pushes both to the default branch. Do
  not bump the version by hand in a pull request: a hand bump can merge with no release behind
  it, and two open pull requests can claim the same version.
- Publish from the commit the workflow pushed, by its SHA. Do not check out the branch again, and
  do not publish on a tag push: the branch may have moved since the bump, and a tag can be moved.
- Authenticate to the registry with OIDC wherever the registry supports it. Keep a long-lived
  token only for a registry that has no trusted publishing, in a secret that only the publishing
  job reads.
- Give the push and the publish to different jobs when the release has more than one job: the job
  that can write to the repository gets no `id-token`, and the job that publishes gets no write
  access to the repository.
- The push to the default branch uses a token in the `RELEASE_TOKEN` secret, read by the pushing
  job only. A person creates it: a fine-grained token limited to this repository with Contents
  read and write, owned by someone on the branch ruleset's bypass list. Hand over those steps;
  never ask for the token's value.
- After a failed publish, re-run the failed jobs. Do not start the workflow again: that bumps the
  version a second time and leaves a tag with nothing published under it. A release that bumps
  and publishes in one job cannot be re-run this way; give it an input that publishes an
  existing tag without bumping.

[references/release-bump-and-push.md](references/release-bump-and-push.md) has the workflow and the reasons; read it
when writing or reviewing a release workflow.

## Hand off the mutations

- Do not run a real `npm publish` or a mutating `npm trust` subcommand. "Bootstrap it" or "set up
  publishing" is not a request for you to run them. When the person asks outright for you to run
  them, do it after the dry run passes. The message that reports it, and any you send before, says
  that the version is public and effectively permanent: it cannot be replaced, and its number cannot
  be used again. It also says that handing the commands over is the safer option and, for a later
  version, that the release workflow is the better route. Only the person can enter a one-time code or
  approve the browser prompt, so hand over a command that stops there.
- Say that the first command creates an externally visible, effectively irreversible package
  version, and the second grants the named workflow publish authority.
- Include the publish command only when bootstrapping a package that does not exist, or when the
  person asks outright to publish a later version by hand. An existing
  package with an empty trust list goes straight to trust setup.
- The commands read the one-time password from the `OTP` shell variable. Tell the human to set it
  first with `read -s OTP`, which keeps the code out of shell history, and to set it again before
  the second command if the code has expired. Tell them not to share or record the code. Warn that
  `--otp` still exposes the code in process arguments while the command runs, and to follow local
  secret-handling policy. Never ask for the code or put a value in the commands.
- An account that signs in with a security key has no code to type. Tell that human to drop
  `--otp=$OTP` and complete the browser prompt npm opens.
- Give the applicable commands with resolved values, in this order, and keep the `cd` and
  `read -s OTP` lines: the publish path is relative, and an account with two-factor authentication
  refuses a publish without the code.

```sh
cd /absolute/repository/root
read -s OTP
npm publish ./relative/package-directory --access public --otp=$OTP
npm trust github @scope/package \
  --repo owner/repository \
  --file release.yml \
  --allow-publish \
  --yes \
  --otp=$OTP
```

- The `cd` target is the directory from which the relative publish path resolves.
- If local policy prohibits publishing from this machine, say so and name the approved environment.
  Keep the same command order.
- Ask the human to confirm the payload, package name, repository, workflow filename, and publish
  permission immediately before running the commands.
- Afterward, have the human verify any newly published version and run `npm trust list` again.
- npm can take several minutes or longer to serve a new version. Until then `npm view` can return
  `E404` or the old `latest`, and the version can appear before its tarball does. When `npm publish`
  exited 0, do not publish again or change credentials: check later, and call the version
  installable only once its tarball downloads.
- Do not retry an authorization or registry failure blindly. Do not fall back to a long-lived npm
  token without explicit direction.
