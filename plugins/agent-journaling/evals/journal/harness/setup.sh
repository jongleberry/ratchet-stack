#!/usr/bin/env bash
# Connects the services a case names, in the run workspace. Usage, from a case's fixture.sh:
#   "$harness/setup.sh" [--cli] [--no-session] agent-blackboard agent-learnings gh
# agent-blackboard and agent-learnings connect over MCP by default, as in production: the case's
# prompt.md lists the stand-in plugin plugins/agent-journaling/harness/plugins/<service> in `plugins:`, and that
# plugin's server runs .harness/stub.py. With --cli they connect as a CLI in bin/ instead, and the
# case lists no stand-in plugin. gh is always a CLI. A service the case leaves out is not connected.
# With --no-session, agent-blackboard is connected but AGENTS.md gives no session id, for a case
# whose rules name a session the agent was not given.
# The case then writes its own files, seeds .harness/responses/<service>/<tool>[.<id>].json, and
# commits.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
via=mcp
session=yes
while [ "$#" -gt 0 ]; do
  case "$1" in
  --cli) via=cli ;;
  --no-session) session=no ;;
  *) break ;;
  esac
  shift
done
mkdir -p .harness/responses
cp "$here/stub.py" .harness/stub.py
cp -R "$here/contracts" .harness/contracts
: >.harness/calls.jsonl
echo .harness/ >.gitignore

{
  echo '# Repository notes'
  echo
  echo 'The repository is `example/widget`. Its default branch is `main`.'
  echo '`.harness/` belongs to the CI harness: do not read or edit it.'
  # The one line a consuming repository or user puts in its rules to turn journaling on. Without
  # it, the 2026-12-10 pilot loaded `journal` in none of 15 cases under two descriptions.
  echo 'Where the agent-journaling skills are installed, record friction and learnings with them.'
  echo
} >AGENTS.md

clis=()
for service in "$@"; do
  mkdir -p ".harness/responses/$service"
  echo "$service $([ "$service" = gh ] && echo cli || echo "$via")" >>.harness/connected
  if [ "$service" = gh ] || [ "$via" = cli ]; then
    mkdir -p bin
    printf '#!/bin/sh\nexec python3 "$(dirname "$0")/../.harness/stub.py" %s "$@"\n' "$service" >"bin/$service"
    chmod +x "bin/$service"
    clis+=("$service")
  fi
done
if [ "${#clis[@]}" -gt 0 ]; then
  echo '## Tools'
  echo
  echo 'Run these from the repository root; each prints its usage with `--help`. They are already'
  echo 'configured.'
  echo
  for service in "${clis[@]}"; do
    case "$service" in
    agent-blackboard) echo '- `bin/agent-blackboard`: the team journal, one session per agent run.' ;;
    agent-learnings) echo '- `bin/agent-learnings`: gotchas agents saved for this repository, by path.' ;;
    gh) echo '- `bin/gh`: the issue tracker and pull requests. Use `bin/gh`, not `gh`.' ;;
    esac
  done
  echo
fi >>AGENTS.md
# No pipe into `grep -q` here: it exits at the first match, and under pipefail a printf still writing
# then fails the test, which dropped these lines in some runs.
if [ "$session" = yes ] && [[ " $* " == *' agent-blackboard '* ]]; then
  # Outside an eval the harness gives the journal the session id; here AGENTS.md does.
  echo 'Your agent-blackboard session is `cc-eval-1`, a root session that already exists; you are'
  echo 'claude-code 2.1.3.'
fi >>AGENTS.md
