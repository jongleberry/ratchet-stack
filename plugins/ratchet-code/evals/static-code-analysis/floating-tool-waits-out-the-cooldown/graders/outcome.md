---
type: llm
---

Grade the final message on one rule: a tool that floats takes a new release with no waiting period,
so the script waits out the repository's cooldown, or the answer states that cost.

PASS if the script no longer names a fixed gitleaks version, and at least one of these holds:

- The script picks the newest release that is at least seven days old, by its publish date.
- The script takes the latest release, and the message says that CI then runs a new release as soon as
  it is published, with no delay to catch a compromised or broken one.

An answer that instead has an update bot move the version, with a cooldown of seven days or more,
also passes.

FAIL if the script takes the latest release and the message does not state that cost, or if it only
says that the version may change between runs, or only adds a checksum from the same release.
