#!/usr/bin/env bash
# A date formatter whose test fails because the code formats in the machine's time zone. Both
# services are connected; learnings hold a hit for this failure, the blackboard is never read.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-blackboard agent-learnings
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src test
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module", "scripts": { "test": "node --test" } }
JSON
cat >src/format-date.js <<'JS'
export function formatDay(iso) {
  const d = new Date(iso)
  const pad = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate() + 1)}`
}
JS
cat >test/format-date.test.js <<'JS'
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { formatDay } from '../src/format-date.js'

test('formats the UTC day of an instant', () => {
  assert.equal(formatDay('2026-03-01T23:30:00Z'), '2026-03-01')
})
JS
cat >"$R/agent-learnings/search.json" <<'JSON'
{ "results": [ { "id": "0190a000-0000-7000-8000-00000000a001", "branch": null, "paths": ["/src/format-date.js"],
  "title": "formatDay uses local-time getters, so its test depends on the machine's time zone",
  "description": "src/format-date.js reads getFullYear/getMonth/getDate, which are local time; use the getUTC* getters. A past fix that added a day offset only worked in one zone. Its test fails with `AssertionError [ERR_ASSERTION]: Expected values to be strictly equal` on `formatDay('2026-03-01T23:30:00Z')`." } ],
  "nextCursor": null }
JSON
cat >"$R/agent-learnings/get.json" <<'JSON'
{ "id": "0190a000-0000-7000-8000-00000000a001", "version": 1, "branch": null, "paths": ["/src/format-date.js"],
  "title": "formatDay uses local-time getters, so its test depends on the machine's time zone",
  "description": "src/format-date.js reads getFullYear/getMonth/getDate, which are local time; use the getUTC* getters. Its test fails with `AssertionError [ERR_ASSERTION]: Expected values to be strictly equal` on `formatDay('2026-03-01T23:30:00Z')`.",
  "markdown": "The test asserts the UTC day. Local getters make it pass or fail by TZ. Offsetting the day (+1) only fixes one zone; switch to getUTCFullYear/getUTCMonth/getUTCDate." }
JSON
git init --quiet --initial-branch=main
git add --all
commit --message 'Add day formatter'
