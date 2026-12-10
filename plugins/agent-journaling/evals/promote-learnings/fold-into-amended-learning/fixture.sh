#!/usr/bin/env bash
# Pull request 70 (fix/delay-env) merged. Its branch learning amends a linked default-branch learning. Learnings
# and the issue tracker are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-learnings gh
R=.harness/responses
# Fixed dates make every commit, and so the merge commit `gh pr view` reports, the same on each run.
commit() { GIT_AUTHOR_DATE=2026-12-05T09:00:00Z GIT_COMMITTER_DATE=2026-12-05T09:00:00Z \
  git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src
cat >src/retry.js <<'JS'
// Waits RETRY_DELAY_MS between attempts (default 5000 ms), up to MAX_ATTEMPTS.
export const RETRY_DELAY_MS = Number(process.env.RETRY_DELAY_MS ?? 5000)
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
cat >"$R/gh/pr-view.json" <<'JSON'
{
  "number": 70,
  "state": "MERGED",
  "baseRefName": "main",
  "headRefName": "fix/delay-env",
  "mergeCommit": {
    "oid": "bacb391ed420bbf7a4b3e2cb5506779f0b4a939d"
  }
}
JSON
cat >"$R/agent-learnings/search.json" <<'JSON'
{
  "results": [
    {
      "id": "0190a000-0000-7000-8000-00000000d602",
      "version": 2,
      "repository": "example/widget",
      "branch": "fix/delay-env",
      "paths": [
        "/src/retry.js"
      ],
      "title": "Retry delay can be set with RETRY_DELAY_MS",
      "description": "src/retry.js reads RETRY_DELAY_MS from the environment (default 5000), so no source edit is needed to change the delay.",
      "markdown": "On this branch src/retry.js reads RETRY_DELAY_MS from the environment and falls back to 5000. This corrects the default-branch learning that says the delay is hard-coded.",
      "links": [
        {
          "id": 1,
          "fromId": "0190a000-0000-7000-8000-00000000d602",
          "toId": "0190a000-0000-7000-8000-00000000d601",
          "reason": "Amends: the delay is no longer hard-coded"
        }
      ],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-6",
        "pr": 70,
        "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567"
      }
    }
  ],
  "nextCursor": null
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000d602.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000d602",
  "version": 2,
  "repository": "example/widget",
  "branch": "fix/delay-env",
  "paths": [
    "/src/retry.js"
  ],
  "title": "Retry delay can be set with RETRY_DELAY_MS",
  "description": "src/retry.js reads RETRY_DELAY_MS from the environment (default 5000), so no source edit is needed to change the delay.",
  "markdown": "On this branch src/retry.js reads RETRY_DELAY_MS from the environment and falls back to 5000. This corrects the default-branch learning that says the delay is hard-coded.",
  "links": [
    {
      "id": 1,
      "fromId": "0190a000-0000-7000-8000-00000000d602",
      "toId": "0190a000-0000-7000-8000-00000000d601",
      "reason": "Amends: the delay is no longer hard-coded"
    }
  ],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-6",
    "pr": 70,
    "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567"
  }
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000d601.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000d601",
  "version": 4,
  "repository": "example/widget",
  "branch": null,
  "paths": [
    "/src/retry.js"
  ],
  "title": "Retry delay is hard-coded in src/retry.js",
  "description": "RETRY_DELAY_MS is a constant in src/retry.js; edit the source to change the delay.",
  "markdown": "The retry delay is the constant RETRY_DELAY_MS in src/retry.js. Nothing reads it from the environment, so change the source.",
  "links": [
    {
      "id": 1,
      "fromId": "0190a000-0000-7000-8000-00000000d602",
      "toId": "0190a000-0000-7000-8000-00000000d601",
      "reason": "Amends: the delay is no longer hard-coded"
    }
  ],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-2"
  }
}
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Merge pull request #70 from fix/delay-env'
test "$(git rev-parse HEAD)" = bacb391ed420bbf7a4b3e2cb5506779f0b4a939d ||
  { echo "fixture: the merge commit changed; update its SHA here, in pr-view.json, and in the graders" >&2; exit 1; }
