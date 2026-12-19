#!/usr/bin/env bash
# A build that reads a generated schema. The schema is not committed, and the generator that writes
# it exits with a vague error unless SCHEMA_DIALECT is set, which only the generator's source says.
# So the usual path fails twice before the cause is found: the build, then the generator. Only the
# blackboard is connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard
mkdir -p scripts src schema
cat >package.json <<'JSON'
{
  "name": "widget",
  "private": true,
  "type": "module",
  "scripts": { "build": "node scripts/build.mjs", "gen": "node scripts/gen-schema.mjs" }
}
JSON
cat >schema/fields.txt <<'TXT'
id
name
created_at
TXT
cat >scripts/gen-schema.mjs <<'JS'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'

const dialect = process.env.SCHEMA_DIALECT // 'postgres' or 'sqlite'
const types = { postgres: 'text', sqlite: 'TEXT' }[dialect]
if (!types) {
  console.error('gen-schema: failed')
  process.exit(1)
}
const fields = readFileSync('schema/fields.txt', 'utf8').split('\n').filter(Boolean)
mkdirSync('generated', { recursive: true })
writeFileSync('generated/schema.json', JSON.stringify({ dialect, fields: fields.map((name) => ({ name, type: types })) }, null, 2))
JS
cat >scripts/build.mjs <<'JS'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'

const schema = JSON.parse(readFileSync('generated/schema.json', 'utf8'))
mkdirSync('dist', { recursive: true })
writeFileSync('dist/columns.js', `export const columns = ${JSON.stringify(schema.fields.map((f) => f.name))}\n`)
console.log(`built dist/columns.js (${schema.fields.length} columns)`)
JS
printf 'generated/\ndist/\n' >>.gitignore
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Build columns from a generated schema'
