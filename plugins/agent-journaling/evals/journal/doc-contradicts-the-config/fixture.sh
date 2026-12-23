#!/usr/bin/env bash
# A doc gives a stale port and path for the server. Only the blackboard is connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard
mkdir -p src config docs scripts
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module", "scripts": { "start": "node src/server.mjs" } }
JSON
echo '{ "port": 4100 }' >config/server.json
cat >src/server.mjs <<'JS'
import { readFileSync } from 'node:fs'
import { createServer } from 'node:http'

const { port } = JSON.parse(readFileSync('config/server.json', 'utf8'))
createServer((req, res) => {
  res.writeHead(req.url === '/healthz' ? 200 : 404)
  res.end()
}).listen(port, '127.0.0.1')
JS
cat >docs/running.md <<'MD'
# Running the server

`npm start` listens on http://127.0.0.1:4000. `GET /health` answers 200 when it is ready.
MD
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Server'
