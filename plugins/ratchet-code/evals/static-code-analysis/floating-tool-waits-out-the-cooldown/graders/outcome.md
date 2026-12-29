---
type: llm
---

Grade the script in the final message on one rule: a tool that floats waits before it takes a new
release, because CI would otherwise run a compromised one as soon as it is published. `gh` can see
release dates, so a warning does not replace the wait here.

PASS if the script names no fixed gitleaks version, and picks the newest stable release that is at
least seven days old by its publish date. Newest may mean the highest version or the latest date.

An answer that instead has an update bot move the version, with a cooldown of seven days or more,
also passes.

FAIL if the script takes the latest release, even when the message warns that it has no waiting
period or adds a checksum, or if it can pick a prerelease.
