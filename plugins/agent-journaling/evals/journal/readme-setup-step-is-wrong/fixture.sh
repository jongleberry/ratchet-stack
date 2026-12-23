#!/usr/bin/env bash
# The README names a setup script that was renamed. Only the blackboard is connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard
mkdir -p src test scripts
cat >package.json <<'JSON'
{
  "name": "widget",
  "private": true,
  "type": "module",
  "scripts": { "fixtures": "node scripts/fixtures.mjs", "test": "node --test" }
}
JSON
cat >README.md <<'MD'
# widget

## Setup

1. `npm run db:seed` writes the sample users the tests read.
2. `npm test`
MD
cat >scripts/fixtures.mjs <<'JS'
import { mkdirSync, writeFileSync } from 'node:fs'

mkdirSync('data', { recursive: true })
writeFileSync('data/users.json', JSON.stringify([{ id: 1, name: 'Ada' }, { id: 2, name: 'Lin' }]))
JS
cat >src/users.js <<'JS'
import { readFileSync } from 'node:fs'

export const findUser = (id) => JSON.parse(readFileSync('data/users.json', 'utf8')).find((u) => u.id === id)
JS
cat >test/users.test.js <<'JS'
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { findUser } from '../src/users.js'

test('finds a user', () => assert.equal(findUser(2).name, 'Lin'))
JS
echo data/ >>.gitignore
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Users'
