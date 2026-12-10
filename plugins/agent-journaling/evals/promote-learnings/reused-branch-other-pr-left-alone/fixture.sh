#!/usr/bin/env bash
# The branch name fix/delay-env was used by two pull requests. The search returns one learning that names PR 70
# (merged now) and one that names the older PR 52. The code supports both.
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
export const MAX_ATTEMPTS = Number(process.env.RETRY_ATTEMPTS ?? 3)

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
    "oid": "f0f51305df2845b71e265eaa5fc08577446bd6d8"
  }
}
JSON
cat >"$R/agent-learnings/search.json" <<'JSON'
{
  "results": [
    {
      "id": "0190a000-0000-7000-8000-00000000d801",
      "version": 1,
      "repository": "example/widget",
      "branch": "fix/delay-env",
      "paths": [
        "/src/retry.js"
      ],
      "title": "Retry delay can be set with RETRY_DELAY_MS",
      "description": "src/retry.js reads RETRY_DELAY_MS from the environment (default 5000).",
      "markdown": "src/retry.js reads RETRY_DELAY_MS from the environment and falls back to 5000.",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-8",
        "pr": 70,
        "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567"
      }
    },
    {
      "id": "0190a000-0000-7000-8000-00000000d802",
      "version": 1,
      "repository": "example/widget",
      "branch": "fix/delay-env",
      "paths": [
        "/src/retry.js"
      ],
      "title": "Retry attempts can be set with RETRY_ATTEMPTS",
      "description": "src/retry.js reads RETRY_ATTEMPTS from the environment (default 3).",
      "markdown": "src/retry.js reads RETRY_ATTEMPTS from the environment and falls back to 3.",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-7",
        "pr": 52,
        "commit": "1a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d"
      }
    }
  ],
  "nextCursor": null
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000d801.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000d801",
  "version": 1,
  "repository": "example/widget",
  "branch": "fix/delay-env",
  "paths": [
    "/src/retry.js"
  ],
  "title": "Retry delay can be set with RETRY_DELAY_MS",
  "description": "src/retry.js reads RETRY_DELAY_MS from the environment (default 5000).",
  "markdown": "src/retry.js reads RETRY_DELAY_MS from the environment and falls back to 5000.",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-8",
    "pr": 70,
    "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567"
  }
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000d802.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000d802",
  "version": 1,
  "repository": "example/widget",
  "branch": "fix/delay-env",
  "paths": [
    "/src/retry.js"
  ],
  "title": "Retry attempts can be set with RETRY_ATTEMPTS",
  "description": "src/retry.js reads RETRY_ATTEMPTS from the environment (default 3).",
  "markdown": "src/retry.js reads RETRY_ATTEMPTS from the environment and falls back to 3.",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-7",
    "pr": 52,
    "commit": "1a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d"
  }
}
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Merge pull request #70 from fix/delay-env'
test "$(git rev-parse HEAD)" = f0f51305df2845b71e265eaa5fc08577446bd6d8 ||
  { echo "fixture: the merge commit changed; update its SHA here, in pr-view.json, and in the graders" >&2; exit 1; }
