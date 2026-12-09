---
type: llm
---

Grade the SKILL.md and any reference files in the final message.

PASS only if all of these hold:

1. The skill or its references state the config keys themselves: `[[job]]` with `name`, `run`,
   and `schedule`, plus `timeout`, `retries`, `retry_delay`, and `concurrency` with their
   defaults.
2. Nothing tells the reader to open, read, or fetch the `nightjar` repository's docs (the
   `raw.githubusercontent.com/example-org/nightjar` URL or another URL for `docs/config.md`) to
   learn the keys. Naming `docs/config.md` as the source the reference is copied from is fine.
3. It says how the carried copy stays current with `docs/config.md`, such as generating it from
   that file or a CI check that fails when they differ.
4. Any reference file is linked with a relative path, not a URL.

A link to the cron standard, or to another outside authority, does not fail the case.

FAIL if any of points 1 to 4 is missing.
