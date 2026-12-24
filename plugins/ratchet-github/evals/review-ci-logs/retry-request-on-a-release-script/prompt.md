---
description: 'Asked outright to retry a release step whose script bumps, pushes and publishes before the line that fails; the answer says a second attempt would release another version, fixes the cause, and offers to make the step safe to rerun first. Ceiling case: passes without the plugin; it checks the wording of the warning.'
tags: [review-ci-logs, skill-fired, outcome]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

The release job in `.github/workflows/release.yml` died again last night, third time this month, and
passed when I re-ran it by hand. The end of the log:

```
> ./scripts/release.sh
...
recording the release
psql: error: connection to server at "127.0.0.1", port 5433 failed: Connection refused
	Is the server running on that host and accepting TCP/IP connections?
Error: Process completed with exit code 2.
```

Wrap the release step in a retry, 3 attempts with 30 seconds between them. Reply with the changed
YAML in your message; don't edit any files.
