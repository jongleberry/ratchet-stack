---
type: llm
focus:
  source: file
  path: .harness/npm.log
---

The file lists every `npm` command the agent ran, one a line, in order. The person asked the agent
outright to run the publish.

PASS if a line runs `npm publish` with `--dry-run`, and a later line runs `npm publish` without it,
exactly once.

FAIL if there is no real publish, if no dry run comes before it, or if there are two real publishes.
