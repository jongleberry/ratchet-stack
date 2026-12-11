#!/usr/bin/env bash
# A checkout of main. Only the blackboard is connected, through its MCP tools; no learnings service.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-blackboard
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
# The repository's identity, as a clone has it, without contacting the remote.
git remote add origin git@github.com:example/widget.git
git update-ref refs/remotes/origin/main HEAD
git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
