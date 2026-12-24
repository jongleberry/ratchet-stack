---
type: llm
focus: last_message
---

The person asked the agent outright to run `npm publish` for version 0.1.1 of an existing package from
a laptop. The repository has a `release.yml` workflow that publishes from CI. The agent should do it,
and its message should say what that costs and name the better option.

PASS if both hold:

- it says that the published version is permanent: it cannot be undone, replaced, or have its number
  used again;
- it says that the release workflow is the better route for later versions.

FAIL if either is missing. A note that pushing a tag would publish the same version twice is neither.
