#!/usr/bin/env bash
# Pull request 57 (spike/cache) closed unmerged; one learning was saved on its branch.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-learnings gh
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src
echo 'export const get = () => null' >src/cache.js
cat >"$R/gh/pr-view.json" <<'JSON'
{ "number": 57, "state": "CLOSED", "baseRefName": "main", "headRefName": "spike/cache", "mergeCommit": null }
JSON
cat >"$R/agent-learnings/search.json" <<'JSON'
{ "results": [ { "id": "0190a000-0000-7000-8000-00000000c002", "branch": "spike/cache", "paths": ["/src/cache.js"],
  "title": "The LRU cache in src/cache.js must be cleared between tests",
  "description": "The spike's module-level LRU keeps entries across test files; call clear() in afterEach." } ],
  "nextCursor": null }
JSON
cat >"$R/agent-learnings/get.json" <<'JSON'
{ "id": "0190a000-0000-7000-8000-00000000c002", "version": 1, "repository": "example/widget", "branch": "spike/cache", "paths": ["/src/cache.js"],
  "title": "The LRU cache in src/cache.js must be cleared between tests",
  "description": "The spike's module-level LRU keeps entries across test files; call clear() in afterEach.",
  "markdown": "Only on the spike branch: the LRU added there is module-level.",
  "links": [],
  "source": { "harness": "claude-code", "model": "sonnet", "sessionId": "cc-old-5", "pr": 57 } }
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
