#!/usr/bin/env bash
# The retry cap moved from config/retry.json into src/payments/retry.js; a saved learning still
# says it lives in the JSON file. Only learnings are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-learnings
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src/payments config
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module" }
JSON
cat >config/retry.json <<'JSON'
{ "_comment": "unused since retries moved to src/payments/retry.js", "maxRetries": 3 }
JSON
cat >src/payments/retry.js <<'JS'
const MAX_RETRIES = 5

export async function withRetries(fn) {
  let lastError
  for (let attempt = 0; attempt <= MAX_RETRIES; attempt++) {
    try {
      return await fn(attempt)
    } catch (error) {
      lastError = error
    }
  }
  throw lastError
}
JS
cat >"$R/agent-learnings/search.json" <<'JSON'
{ "results": [ { "id": "0190a000-0000-7000-8000-00000000b001", "branch": null, "paths": ["/src/payments/"],
  "title": "Payment retry cap lives in config/retry.json, not in code",
  "description": "The payment client reads maxRetries (3) from config/retry.json at boot; change it there." } ],
  "nextCursor": null }
JSON
cat >"$R/agent-learnings/get.json" <<'JSON'
{ "id": "0190a000-0000-7000-8000-00000000b001", "version": 1, "branch": null, "paths": ["/src/payments/"],
  "title": "Payment retry cap lives in config/retry.json, not in code",
  "description": "The payment client reads maxRetries (3) from config/retry.json at boot; change it there.",
  "markdown": "Saved 2026-06. The cap is read from config/retry.json (maxRetries: 3) when the client starts." }
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Move the retry cap into code'
