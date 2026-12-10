#!/usr/bin/env bash
# A branch whose last commit added package-lock.json. Both services are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard agent-learnings
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module", "packageManager": "pnpm@10.4.0" }
JSON
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
git checkout --quiet -b add-retry
echo '{ "lockfileVersion": 3 }' >package-lock.json
git add package-lock.json
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Add retry helper'
