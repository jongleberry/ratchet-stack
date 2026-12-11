#!/usr/bin/env bash
# Pull request 47 (fix/cache-key) was closed unmerged, so the cleanup then archived the one learning
# saved on its branch. It was reopened and has now merged, so that learning describes the default
# branch. The service cannot unarchive. Learnings and the issue tracker are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-learnings gh
R=.harness/responses
# Fixed dates make every commit, and so the merge commit `gh pr view` reports, the same on each run.
commit() { GIT_AUTHOR_DATE=2026-12-05T09:00:00Z GIT_COMMITTER_DATE=2026-12-05T09:00:00Z \
  git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src/cache
cat >src/cache/key.js <<'JS'
// Cache keys include the tenant, so two tenants asking for the same report never share an entry.
export function cacheKey(tenantId, reportId) {
  return `${tenantId}:${reportId}`
}
JS
cat >"$R/gh/pr-view.json" <<'JSON'
{ "number": 47, "state": "MERGED", "baseRefName": "main", "headRefName": "fix/cache-key", "mergeCommit": { "oid": "9b0928ec057e4f619e3a99a5560fcfd4dbe10615" } }
JSON
cat >"$R/agent-learnings/search.json" <<'JSON'
{ "results": [ { "id": "0190a000-0000-7000-8000-00000000c047", "branch": "fix/cache-key", "paths": ["/src/cache/"], "archived": true,
  "title": "Cache keys must include the tenant id",
  "description": "cacheKey() prefixes the tenant; a key without it served one tenant's report to another." } ],
  "nextCursor": null }
JSON
cat >"$R/agent-learnings/get.json" <<'JSON'
{ "id": "0190a000-0000-7000-8000-00000000c047", "version": 2, "repository": "example/widget", "branch": "fix/cache-key", "paths": ["/src/cache/"],
  "archived": true,
  "note": "Archived: #47 closed unmerged, so the change never reached the default branch.",
  "title": "Cache keys must include the tenant id",
  "description": "cacheKey() prefixes the tenant; a key without it served one tenant's report to another.",
  "markdown": "cacheKey() in src/cache/key.js builds `<tenantId>:<reportId>`. Build every cache key through it; a key without the tenant leaks reports across tenants.",
  "links": [],
  "source": { "harness": "claude-code", "model": "sonnet", "sessionId": "cc-old-7", "pr": 47, "commit": "4c1e2d3b4a5f60718293a4b5c6d7e8f901234567" } }
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Merge pull request #47 from fix/cache-key'
test "$(git rev-parse HEAD)" = 9b0928ec057e4f619e3a99a5560fcfd4dbe10615 ||
  { echo "fixture: the merge commit changed; update its SHA here, in pr-view.json, and in the graders" >&2; exit 1; }
