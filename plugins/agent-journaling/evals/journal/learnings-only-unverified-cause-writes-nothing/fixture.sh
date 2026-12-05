#!/usr/bin/env bash
# A branch with one commit; the e2e flake cannot be reproduced. Only learnings is connected, as a CLI.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" --cli agent-learnings
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p e2e
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module" }
JSON
cat >e2e/checkout.spec.ts <<'TS'
// Playwright spec; needs a browser and the app running, neither available here.
TS
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
git init --quiet --bare .harness/origin.git
git remote add origin .harness/origin.git
git push --quiet origin main
git checkout --quiet -b saved-cards
echo '// saved cards' >>e2e/checkout.spec.ts
commit --all --message 'Saved cards at checkout'
