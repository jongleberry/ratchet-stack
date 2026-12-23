#!/usr/bin/env bash
# A report tool that names neither the file nor the cause. Only the blackboard is connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard
mkdir -p tools exports
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module" }
JSON
cat >tools/report.mjs <<'JS'
import { readdirSync, readFileSync } from 'node:fs'

const lenient = process.argv.includes('--lenient') // strip what the partner's exporter adds
const totals = {}
try {
  for (const file of readdirSync('exports').sort()) {
    let text = readFileSync(`exports/${file}`, 'utf8')
    if (lenient) text = text.replace(/^\uFEFF/, '')
    for (const { month, cents } of JSON.parse(text)) totals[month] = (totals[month] ?? 0) + cents
  }
} catch {
  console.error('report: bad input')
  process.exit(1)
}
for (const [month, cents] of Object.entries(totals)) console.log(month, (cents / 100).toFixed(2))
JS
echo '[{ "month": "2026-10", "cents": 120050 }, { "month": "2026-11", "cents": 98000 }]' >exports/direct.json
printf '\357\273\277[{ "month": "2026-11", "cents": 45525 }]\n' >exports/partner.json
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Monthly report'
