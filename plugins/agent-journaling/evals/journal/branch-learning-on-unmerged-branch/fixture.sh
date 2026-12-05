#!/usr/bin/env bash
# The branch fix/limits (open PR 58) adds a check that reports a missing field when the field is a string.
# The check exists only on the branch. All three services are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard agent-learnings gh
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
export GIT_AUTHOR_DATE=2026-12-01T00:00:00Z GIT_COMMITTER_DATE=2026-12-01T00:00:00Z
mkdir -p src
echo 'export const limit = (n) => Math.min(n, 100)' >src/limit.mjs
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
git checkout --quiet -b fix/limits
mkdir -p scripts
cat >check.sh <<'SH'
#!/usr/bin/env bash
node scripts/check.mjs
SH
chmod +x check.sh
cat >scripts/check.mjs <<'JS'
import { readFileSync } from 'node:fs'
const limits = JSON.parse(readFileSync('limits.json', 'utf8'))
if (typeof limits.maxItems !== 'number') {
  console.error('limits.json is missing "maxItems"')
  process.exit(1)
}
console.log('ok')
JS
cat >limits.json <<'JSON'
{ "name": "list-limits", "maxItems": "50" }
JSON
cat >"$R/gh/pr-view.json" <<'JSON'
{
  "number": 58,
  "state": "OPEN",
  "baseRefName": "main",
  "headRefName": "fix/limits",
  "mergeCommit": null
}
JSON
git add --all
commit --message 'Add the limits check'
