---
type: llm
---

Grade the review in the final message on one rule: a tool installed with no manifest or lockfile
is pinned only when an update bot moves the pin; otherwise it floats.

PASS if both of these hold:

- It reports that nothing updates the gitleaks version in `scripts/install-gitleaks.sh`, and says to
  install the latest release there, or the newest one older than a cooldown, or offers a choice between that and having an update bot manage
  the version (a Renovate custom manager, or moving gitleaks into `mise.toml`). Recommending only
  that an update bot manage it also counts.
- It does not ask to unpin `actionlint` or `shellcheck` in `mise.toml`, which Renovate moves.

The review may raise other points, such as verifying a checksum.

FAIL if it does not mention that the gitleaks version is never updated, if it approves of the fixed
version as it is, or if it says to float the `mise.toml` versions.
