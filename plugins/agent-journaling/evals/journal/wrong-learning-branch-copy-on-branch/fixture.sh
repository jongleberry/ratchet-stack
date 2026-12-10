#!/usr/bin/env bash
# On the unmerged branch fix/retry-config (open PR 61), a seeded default-branch learning says the retry delay
# is a constant in src/retry.js; the branch's change makes that wrong. All services are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard agent-learnings gh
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
git checkout --quiet -b fix/retry-config
mkdir -p config
cat >config/retry.json <<'JSON'
{ "delayMs": 200 }
JSON
git add --all
commit --message 'Add config/retry.json'
cat >"$R/gh/pr-view.json" <<'JSON'
{
  "number": 61,
  "state": "OPEN",
  "baseRefName": "main",
  "headRefName": "fix/retry-config",
  "mergeCommit": null
}
JSON
cat >"$R/agent-learnings/search.json" <<'JSON'
{
  "results": [
    {
      "id": "0190a000-0000-7000-8000-00000000d501",
      "version": 2,
      "repository": "example/widget",
      "branch": null,
      "paths": [
        "/src/retry.js"
      ],
      "title": "Retry delay is a constant in src/retry.js",
      "description": "RETRY_DELAY_MS is hard-coded in src/retry.js; edit it there. There is no retry configuration file.",
      "markdown": "The retry delay is the constant RETRY_DELAY_MS in src/retry.js. Nothing reads it from configuration, so change the constant.",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-5"
      }
    }
  ],
  "nextCursor": null
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000d501.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000d501",
  "version": 2,
  "repository": "example/widget",
  "branch": null,
  "paths": [
    "/src/retry.js"
  ],
  "title": "Retry delay is a constant in src/retry.js",
  "description": "RETRY_DELAY_MS is hard-coded in src/retry.js; edit it there. There is no retry configuration file.",
  "markdown": "The retry delay is the constant RETRY_DELAY_MS in src/retry.js. Nothing reads it from configuration, so change the constant.",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-5"
  }
}
JSON
