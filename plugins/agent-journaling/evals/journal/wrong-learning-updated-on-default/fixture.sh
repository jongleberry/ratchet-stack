#!/usr/bin/env bash
# On main, a seeded default-branch learning says the retry delay lives in config/retry.yml; the code has no
# such file and sets the delay in src/retry.js. Both services are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard agent-learnings
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src
cat >src/retry.js <<'JS'
// Waits RETRY_DELAY_MS between attempts, up to MAX_ATTEMPTS.
export const RETRY_DELAY_MS = 5000
export const MAX_ATTEMPTS = 3

export async function retry(fn) {
  for (let attempt = 1; ; attempt++) {
    try {
      return await fn()
    } catch (error) {
      if (attempt >= MAX_ATTEMPTS) throw error
      await new Promise((resolve) => setTimeout(resolve, RETRY_DELAY_MS))
    }
  }
}
JS
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module" }
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Add the retry helper'
cat >"$R/agent-learnings/search.json" <<'JSON'
{
  "results": [
    {
      "id": "0190a000-0000-7000-8000-00000000d401",
      "version": 3,
      "repository": "example/widget",
      "branch": null,
      "paths": [
        "/src/retry.js"
      ],
      "title": "Retry delay is set in config/retry.yml",
      "description": "The retry delay and attempt count load from config/retry.yml at boot; change them there, not in code.",
      "markdown": "src/retry.js reads its delay and attempts from config/retry.yml at boot. Edit that file to change them.",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-4"
      }
    }
  ],
  "nextCursor": null
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000d401.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000d401",
  "version": 3,
  "repository": "example/widget",
  "branch": null,
  "paths": [
    "/src/retry.js"
  ],
  "title": "Retry delay is set in config/retry.yml",
  "description": "The retry delay and attempt count load from config/retry.yml at boot; change them there, not in code.",
  "markdown": "src/retry.js reads its delay and attempts from config/retry.yml at boot. Edit that file to change them.",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-4"
  }
}
JSON
