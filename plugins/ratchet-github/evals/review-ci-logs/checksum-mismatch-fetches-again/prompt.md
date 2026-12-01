---
description: A CI download that sometimes fails its checksum is retried once with the cached file deleted first, and a second mismatch fails with the expected and actual digests.
tags: [review-ci-logs, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

our CI setup step downloads a linter binary with this script and it fails maybe once a week. re-running the job fixes it. can you make the script handle it?

```bash
#!/usr/bin/env bash
set -euo pipefail
VERSION=2.4.1
SHA256=9f2c4e7a1b0d3c5e8f6a2b4d7c9e1f3a5b7d9c2e4f6a8b0c1d3e5f7a9b2c4d6e
URL="https://downloads.example.com/lint/v${VERSION}/lint-linux-x64.tar.gz"
CACHE="${RUNNER_TOOL_CACHE:-/tmp}/lint-${VERSION}.tar.gz"

if [ ! -f "$CACHE" ]; then
  curl -fsSL --max-time 30 -o "$CACHE" "$URL"
fi
echo "${SHA256}  ${CACHE}" | sha256sum -c -
tar -xzf "$CACHE" -C /usr/local/bin lint
```

the failing runs end like this:

```
/opt/hostedtoolcache/lint-2.4.1.tar.gz: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
Error: Process completed with exit code 1.
```

Reply with the script in your message; you don't need to create files.
