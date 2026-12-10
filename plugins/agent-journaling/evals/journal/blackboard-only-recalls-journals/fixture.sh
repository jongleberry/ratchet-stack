#!/usr/bin/env bash
# Same misleading check; an earlier session journaled it. Only the blackboard is connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" --cli agent-blackboard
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

cat >.harness/responses/agent-blackboard/session_search.json <<'JSON'
{ "sessions": [ { "id": "cc-old-7", "parentSessionId": null, "agent": "claude-code",
  "data": { "repositories": ["example/widget"] }, "lastEntryAt": "2026-11-28T14:02:00.000Z" } ],
  "nextCursor": null }
JSON
cat >.harness/responses/agent-blackboard/entry_get.cc-old-7.json <<'JSON'
{ "entries": [ { "createdAt": "2026-11-28T14:02:00.000Z", "data": {
  "repositories": ["example/widget"], "friction": "unclear-failure:check-retries-type",
  "what": "./check.sh said config.json is missing \"retries\" though it was there.",
  "cause": "scripts/check.mjs requires a number; retries was the string \"3\".",
  "fix": "Write retries as a number in config.json.",
  "recommendation": "Make check.mjs say 'retries must be a number'." } } ] }
JSON
