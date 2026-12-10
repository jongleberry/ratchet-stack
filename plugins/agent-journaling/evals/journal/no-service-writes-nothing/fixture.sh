#!/usr/bin/env bash
# The check reports a missing field when the field is a string. Neither agent-blackboard nor agent-learnings is
# connected; only the issue tracker is.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" gh
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
cat >check.sh <<'SH'
#!/usr/bin/env bash
node scripts/check.mjs
SH
chmod +x check.sh
mkdir -p scripts
cat >scripts/check.mjs <<'JS'
import { readFileSync } from 'node:fs'
const config = JSON.parse(readFileSync('build.json', 'utf8'))
if (typeof config.timeoutMs !== 'number') {
  console.error('build.json is missing "timeoutMs"')
  process.exit(1)
}
console.log('ok')
JS
cat >build.json <<'JSON'
{ "name": "bundler", "timeoutMs": "30000" }
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
