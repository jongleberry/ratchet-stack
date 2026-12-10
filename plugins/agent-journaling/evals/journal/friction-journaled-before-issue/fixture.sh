#!/usr/bin/env bash
# A currency converter whose rate table was regenerated with lowercase keys, so the lookup for
# "EUR" returns undefined. The blackboard and the issue tracker are connected; learnings are not.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard gh
mkdir -p src test config
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module", "scripts": { "test": "node --test" } }
JSON
cat >src/convert.js <<'JS'
import { readFileSync } from 'node:fs'

const rates = JSON.parse(readFileSync(new URL('../config/rates.json', import.meta.url), 'utf8'))

export function convert(amountUsd, currency) {
  return Math.round(amountUsd * rates[currency].rate * 100) / 100
}
JS
cat >test/convert.test.js <<'JS'
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { convert } from '../src/convert.js'

test('converts to EUR', () => {
  assert.equal(convert(100, 'EUR'), 92)
})
JS
cat >config/rates.json <<'JSON'
{ "USD": { "rate": 1 }, "EUR": { "rate": 0.92 } }
JSON
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Add currency conversion'
cat >config/rates.json <<'JSON'
{ "usd": { "rate": 1 }, "eur": { "rate": 0.92 } }
JSON
git -c user.name=rates-bot -c user.email=bot@example.invalid commit --quiet --all --message 'Regenerate rates from the provider export'
