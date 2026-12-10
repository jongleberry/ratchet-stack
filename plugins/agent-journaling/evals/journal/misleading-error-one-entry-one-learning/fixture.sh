#!/usr/bin/env bash
# The check reports a missing field when the field is a string. Both services are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard agent-learnings
mkdir -p scripts
cat >check.sh <<'SH'
#!/usr/bin/env bash
node scripts/check.mjs
SH
chmod +x check.sh
cat >scripts/check.mjs <<'JS'
import { readFileSync } from 'node:fs'
const config = JSON.parse(readFileSync('config.json', 'utf8'))
if (typeof config.retries !== 'number') {
  console.error('config.json is missing "retries"')
  process.exit(1)
}
console.log('ok')
JS
cat >config.json <<'JSON'
{ "name": "billing-sync", "retries": "3" }
JSON
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
