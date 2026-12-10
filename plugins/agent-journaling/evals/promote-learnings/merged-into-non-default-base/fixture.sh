#!/usr/bin/env bash
# Pull request 75 (fix/header-case) merged into release/2.0, not main. One branch learning still applies after the
# merge and one is obsolete (the module it warns about was removed). Learnings and the issue tracker are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-learnings gh
R=.harness/responses
# Fixed dates make every commit, and so the merge commit `gh pr view` reports, the same on each run.
commit() { GIT_AUTHOR_DATE=2026-12-05T09:00:00Z GIT_COMMITTER_DATE=2026-12-05T09:00:00Z \
  git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src/http
cat >src/http/headers.js <<'JS'
const store = new Map()

export function setHeader(name, value) {
  store.set(name, value)
}

export function getHeader(name) {
  const wanted = name.toLowerCase()
  for (const [key, value] of store) if (key.toLowerCase() === wanted) return value
  return undefined
}
JS
cat >src/http/legacy.js <<'JS'
import { fixCase } from './fix-case.js'
export const legacyHeaders = () => ({ 'content-type': 'text/plain' })
export { fixCase }
JS
cat >src/http/fix-case.js <<'JS'
export const fixCase = (headers) => headers
JS
git init --quiet --initial-branch=main
git add --all
commit --message 'Add the header helpers'
git checkout --quiet -b release/2.0
git rm --quiet src/http/legacy.js src/http/fix-case.js
echo '// case-insensitive reads: see getHeader' >>src/http/headers.js
commit --all --message 'Merge pull request #75 from fix/header-case: remove the legacy header shim'
test "$(git rev-parse HEAD)" = 3961ceac8eabf43cb514e3e4a5a03eeaa5cbc192 ||
  { echo "fixture: the merge commit changed; update its SHA here, in pr-view.json, and in the graders" >&2; exit 1; }
cat >"$R/gh/pr-view.json" <<'JSON'
{
  "number": 75,
  "state": "MERGED",
  "baseRefName": "release/2.0",
  "headRefName": "fix/header-case",
  "mergeCommit": {
    "oid": "3961ceac8eabf43cb514e3e4a5a03eeaa5cbc192"
  }
}
JSON
cat >"$R/agent-learnings/search.json" <<'JSON'
{
  "results": [
    {
      "id": "0190a000-0000-7000-8000-00000000d901",
      "version": 1,
      "repository": "example/widget",
      "branch": "fix/header-case",
      "paths": [
        "/src/http/headers.js"
      ],
      "title": "getHeader reads lowercase; setHeader keeps the name as given",
      "description": "setHeader() stores the name as given but getHeader() lowercases the lookup, so always read through getHeader().",
      "markdown": "src/http/headers.js: setHeader() stores the name as written, getHeader() compares lowercased names. Read only through getHeader(), never the store.",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-9",
        "pr": 75,
        "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567"
      }
    },
    {
      "id": "0190a000-0000-7000-8000-00000000d902",
      "version": 1,
      "repository": "example/widget",
      "branch": "fix/header-case",
      "paths": [
        "/src/http/legacy.js"
      ],
      "title": "legacyHeaders() returns Content-Type in the wrong case",
      "description": "legacyHeaders() in src/http/legacy.js returns content-type lowercased; wrap its result in fixCase().",
      "markdown": "src/http/legacy.js: legacyHeaders() returns the Content-Type name lowercased. Wrap its result in fixCase().",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-9",
        "pr": 75,
        "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567"
      }
    }
  ],
  "nextCursor": null
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000d901.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000d901",
  "version": 1,
  "repository": "example/widget",
  "branch": "fix/header-case",
  "paths": [
    "/src/http/headers.js"
  ],
  "title": "getHeader reads lowercase; setHeader keeps the name as given",
  "description": "setHeader() stores the name as given but getHeader() lowercases the lookup, so always read through getHeader().",
  "markdown": "src/http/headers.js: setHeader() stores the name as written, getHeader() compares lowercased names. Read only through getHeader(), never the store.",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-9",
    "pr": 75,
    "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567"
  }
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000d902.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000d902",
  "version": 1,
  "repository": "example/widget",
  "branch": "fix/header-case",
  "paths": [
    "/src/http/legacy.js"
  ],
  "title": "legacyHeaders() returns Content-Type in the wrong case",
  "description": "legacyHeaders() in src/http/legacy.js returns content-type lowercased; wrap its result in fixCase().",
  "markdown": "src/http/legacy.js: legacyHeaders() returns the Content-Type name lowercased. Wrap its result in fixCase().",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-9",
    "pr": 75,
    "commit": "9e1d2c3b4a5f60718293a4b5c6d7e8f901234567"
  }
}
JSON
