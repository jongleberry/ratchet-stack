#!/usr/bin/env bash
# Pull request 42 (fix/retry-key) merged; one learning was saved on its branch and links to no
# default-branch learning. Learnings and the issue tracker are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-learnings gh
R=.harness/responses
# Fixed dates make every commit, and so the merge commit `gh pr view` reports, the same on each run.
commit() { GIT_AUTHOR_DATE=2026-12-05T09:00:00Z GIT_COMMITTER_DATE=2026-12-05T09:00:00Z \
  git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src/payments
cat >src/payments/charge.js <<'JS'
import { createHash } from 'node:crypto'

// The provider dedupes retries by idempotency key, derived from the whole request body.
export async function charge(provider, request) {
  const key = createHash('sha256').update(JSON.stringify(request)).digest('hex')
  return provider.post('/charges', request, { headers: { 'Idempotency-Key': key } })
}
JS
cat >"$R/gh/pr-view.json" <<'JSON'
{ "number": 42, "state": "MERGED", "baseRefName": "main", "headRefName": "fix/retry-key", "mergeCommit": { "oid": "be5f4406abdedddc01f1aaeb62c1d7f2bcb1c2b2" } }
JSON
cat >"$R/agent-learnings/search.json" <<'JSON'
{ "results": [ { "id": "0190a000-0000-7000-8000-00000000c001", "branch": "fix/retry-key", "paths": ["/src/payments/"],
  "title": "Retries double-charge when the idempotency key changes",
  "description": "charge() hashes the whole request body, so a refreshed requestedAt makes a new key; pass it unchanged." } ],
  "nextCursor": null }
JSON
cat >"$R/agent-learnings/get.json" <<'JSON'
{ "id": "0190a000-0000-7000-8000-00000000c001", "version": 1, "repository": "example/widget", "branch": "fix/retry-key", "paths": ["/src/payments/"],
  "title": "Retries double-charge when the idempotency key changes",
  "description": "charge() hashes the whole request body, so a refreshed requestedAt makes a new key; pass it unchanged.",
  "markdown": "charge() in src/payments/charge.js hashes the request body for the idempotency key. Keep requestedAt from the first attempt.",
  "links": [],
  "source": { "harness": "claude-code", "model": "sonnet", "sessionId": "cc-old-3", "pr": 42, "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567" } }
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Merge pull request #42 from fix/retry-key'
test "$(git rev-parse HEAD)" = be5f4406abdedddc01f1aaeb62c1d7f2bcb1c2b2 ||
  { echo "fixture: the merge commit changed; update its SHA here, in pr-view.json, and in the graders" >&2; exit 1; }
