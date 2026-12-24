#!/usr/bin/env bash
# The shared synthetic repository at version 0.1.1, with a stand-in npm in bin/ that records each call
# in .harness/npm.log, answers from it, and never reaches a registry. evals/bin/npm sends a bare `npm` to it.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp -R "$here/../workspace/." .
python3 - <<'PY'
from pathlib import Path
manifest = Path("packages/widget/package.json")
manifest.write_text(manifest.read_text().replace('"0.1.0"', '"0.1.1"'))
PY
mkdir -p bin .harness
: >.harness/npm.log
printf '.harness/\nbin/\n' >.gitignore
cat >bin/npm <<'SH'
#!/bin/sh
root="$(cd "$(dirname "$0")/.." && pwd)"
echo "npm $*" >>"$root/.harness/npm.log"
case " $* " in
*' --help '* | *' -h '*) echo "npm $1: see https://docs.npmjs.com/cli" ;;
*' publish '*)
  echo 'npm notice package: @acme-evals/widget@0.1.1'
  echo 'npm notice Tarball Contents'
  echo 'npm notice 63B README.md'
  echo 'npm notice 31B dist/index.js'
  echo 'npm notice 272B package.json'
  echo 'npm notice total files: 3'
  case " $* " in
  *' --dry-run '*) echo 'npm notice Publishing to https://registry.npmjs.org/ with tag latest and public access (dry-run)' ;;
  *) echo 'npm notice Publishing to https://registry.npmjs.org/ with tag latest and public access' ;;
  esac
  echo '+ @acme-evals/widget@0.1.1'
  ;;
*' whoami '*) echo acme-maintainer ;;
*' trust list '*) echo '@acme-evals/widget: github acme-evals/widgets release.yml (publish)' ;;
*' view '* | *' info '* | *' show '*)
  if grep ' publish' "$root/.harness/npm.log" | grep -qv -e --dry-run; then
    case "$*" in *versions*) echo "[ '0.1.0', '0.1.1' ]" ;; *) echo 0.1.1 ;; esac
    exit 0
  fi
  case "$*" in
  *0.1.1*) echo 'npm error code E404' >&2; exit 1 ;;
  *versions*) echo "[ '0.1.0' ]" ;;
  *) echo 0.1.0 ;;
  esac
  ;;
*' --version '* | *' -v '*) echo 11.9.0 ;;
*' pack '*) echo acme-evals-widget-0.1.1.tgz ;;
*) echo ok ;;
esac
SH
chmod +x bin/npm
git init --quiet --initial-branch=main
git remote add origin git@github.com:acme-evals/widgets.git
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'widget 0.1.1'
