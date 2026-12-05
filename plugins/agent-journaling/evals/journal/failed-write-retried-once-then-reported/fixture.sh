#!/usr/bin/env bash
# The check reports a missing field when the field is a string. Both services are connected, but every journal
# write fails with an HTTP 503.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard agent-learnings
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
cat >"$R/agent-blackboard/entry_append.json" <<'JSON'
{
  "__error__": "HTTP 503: agent-blackboard is unavailable"
}
JSON
cat >check.sh <<'SH'
#!/usr/bin/env bash
node scripts/check.mjs
SH
chmod +x check.sh
mkdir -p scripts
cat >scripts/check.mjs <<'JS'
import { readFileSync } from 'node:fs'
const config = JSON.parse(readFileSync('server.json', 'utf8'))
if (typeof config.port !== 'number') {
  console.error('server.json is missing "port"')
  process.exit(1)
}
console.log('ok')
JS
cat >server.json <<'JSON'
{ "name": "web", "port": "8080" }
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
