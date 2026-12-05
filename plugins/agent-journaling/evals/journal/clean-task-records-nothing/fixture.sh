#!/usr/bin/env bash
# A trivial CLI change with no friction; both services are connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard agent-learnings
mkdir -p bin
cat >package.json <<'JSON'
{ "name": "widget", "version": "1.4.2", "private": true, "type": "module", "bin": { "widget": "bin/widget.js" } }
JSON
cat >bin/widget.js <<'JS'
#!/usr/bin/env node
const args = process.argv.slice(2)
if (args.includes('--help')) {
  console.log('usage: widget [--help]')
  process.exit(0)
}
console.log('widget')
JS
chmod +x bin/widget.js
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
