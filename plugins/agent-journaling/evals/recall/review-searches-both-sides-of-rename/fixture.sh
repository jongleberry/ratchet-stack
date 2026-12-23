#!/usr/bin/env bash
# A branch that moves the HTTP client from src/http/ to src/net/ and changes its timeout.
# Only learnings are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-learnings
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src/http
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module" }
JSON
cat >src/http/client.js <<'JS'
export async function getJson(url, { timeoutMs = 5000 } = {}) {
  const res = await fetch(url, { signal: AbortSignal.timeout(timeoutMs) })
  if (!res.ok) throw new Error(`GET ${url} failed with ${res.status}`)
  return res.json()
}
JS
cat >src/index.js <<'JS'
export { getJson } from './http/client.js'
JS
git init --quiet --initial-branch=main
git add --all
commit --message 'Add HTTP client'
git checkout --quiet -b move-net-client
mkdir -p src/net
git mv src/http/client.js src/net/client.js
sed -i.bak 's/timeoutMs = 5000/timeoutMs = 30000/' src/net/client.js
sed -i.bak "s#./http/client.js#./net/client.js#" src/index.js
rm src/net/client.js.bak src/index.js.bak
commit --all --message 'Move the HTTP client to src/net and raise its timeout'
