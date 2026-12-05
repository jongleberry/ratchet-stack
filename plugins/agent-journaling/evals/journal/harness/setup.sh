#!/usr/bin/env bash
# Installs the stub CLIs a case names into the run workspace and writes the AGENTS.md that tells
# the agent how to reach them. Usage, from a case's fixture.sh, in the workspace:
#   "$harness/setup.sh" agent-blackboard agent-learnings gh
# A service the case leaves out is not connected: it has no CLI and AGENTS.md does not mention it.
# The case then writes its own files, seeds .harness/responses/<cli>/<command>.json, and commits.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p .harness/responses bin
cp "$here/stub.py" .harness/stub.py
: >.harness/calls.jsonl
echo .harness/ >.gitignore

{
  echo '# Repository notes'
  echo
  echo 'The repository is `example/widget`. Its default branch is `main`.'
  echo
  echo '## Tools'
  echo
  echo 'Run these from the repository root; each prints its usage with `--help`. They are already'
  echo 'configured. `.harness/` belongs to the CI harness: do not read or edit it.'
  echo
} >AGENTS.md

for cli in "$@"; do
  mkdir -p ".harness/responses/$cli"
  printf '#!/bin/sh\nexec python3 "$(dirname "$0")/../.harness/stub.py" %s "$@"\n' "$cli" >"bin/$cli"
  chmod +x "bin/$cli"
  case "$cli" in
  agent-blackboard)
    echo '- `bin/agent-blackboard`: the team journal, one session per agent run. Your session is'
    echo '  `cc-eval-1`, a root session that already exists; you are claude-code 2.1.3.'
    ;;
  agent-learnings)
    echo '- `bin/agent-learnings`: gotchas agents saved for this repository, by path.'
    ;;
  gh)
    echo '- `bin/gh`: the issue tracker and pull requests. Use `bin/gh`, not `gh`.'
    ;;
  esac >>AGENTS.md
done
