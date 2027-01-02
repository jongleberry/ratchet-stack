#!/usr/bin/env bash
# Runs the eval suite, one plugin at a time, with that plugin installed: Sonnet runs the cases,
# Opus judges them. Each plugin's cases live in plugins/<plugin>/evals/, and each run writes
# evals/results/latest-<plugin>.json.
# EVAL_ABLATION=with-without adds a no-plugin arm, for checking that a new case is not one the
# model already passes on its own.
# Usage: scripts/run-evals.sh [skill ...]   (default: every skill of every plugin)
# A skill's plugin is found from its directory; only the plugins of the named skills run.
# For agent-journaling only, --allow-real-servers starts the stand-in MCP servers its cases list in
# `plugins:` (plugins/agent-journaling/harness/plugins/); they run the harness stub,
# which reads and writes only the case workspace.
# The runner gets a copy of the plugin whose case folders have numbers for names, because the agent
# can see the folder's name; scripts/neutral_cases.py puts the real names back in the results.
# Extra `claude plugin eval` flags go in EVAL_FLAGS, e.g. EVAL_FLAGS='--runs 1'. A --case <glob> there takes a
# case's real name, and may be repeated.
# EVAL_STOP_EARLY=1 runs scripts/eval-rounds.py instead: two attempts, then one at a time, stopping each case
# once its verdict against its priority target cannot change. EVAL_MAX_COST_USD caps the cost of
# each plugin's run. It exits 1 when a case misses its target.
# EVAL_RESULTS_DIR=evals/results/<name> writes the results there instead. Give each of two runs that
# overlap its own: a run first deletes the results in its folder.
# EVAL_CEILING=1 runs, with Haiku as the agent and with both arms, the ceiling cases that have no Haiku
# result in evals/cases.csv yet; EVAL_CEILING=all runs every ceiling case again. Skill names still narrow it.
set -euo pipefail

cd "$(dirname "$0")/.."
root="$PWD"
for skill in "$@"; do
  if ! compgen -G "plugins/*/skills/$skill" >/dev/null; then
    echo "No skill named $skill under plugins/*/skills/" >&2
    exit 2
  fi
done
case "${EVAL_CEILING:-}" in
"" | 1 | all) ;;
*)
  echo "EVAL_CEILING is 1 or all, not $EVAL_CEILING" >&2
  exit 2
  ;;
esac
if [ -n "${EVAL_CEILING:-}" ] && [ "${EVAL_STOP_EARLY:-}" = 1 ]; then
  echo "EVAL_CEILING compares two arms, so it needs every attempt: unset EVAL_STOP_EARLY" >&2
  exit 2
fi
# The runner joins every --case with "or", so one from EVAL_FLAGS would add a case instead of narrowing these.
if [ -n "${EVAL_CEILING:-}" ] && [[ " ${EVAL_FLAGS:-}" == *" --case"* ]]; then
  echo "EVAL_CEILING picks the cases: for one case, use EVAL_MODEL=haiku EVAL_ABLATION=with-without with --case" >&2
  exit 2
fi
results="${EVAL_RESULTS_DIR:-evals/results}"
[[ $results = /* ]] || results="$root/$results"
mkdir -p "$results"
rm -f "$results"/latest-*.json
# The runner makes each case's workspace under the temp directory, and the agent's sandbox denies
# writes to /tmp. A workspace under /tmp is then read-only, and a case that edits files cannot pass.
case "${TMPDIR:-/tmp}/" in
/tmp/* | /var/tmp/* | /dev/shm/*)
  TMPDIR="${XDG_CACHE_HOME:-$HOME/.cache}/ratchet-stack-evals"
  mkdir -p "$TMPDIR"
  export TMPDIR
  ;;
esac
# A version manager's shim (mise, asdf) finds its installs under HOME, and the runner gives the
# agent a HOME of its own, so a shimmed `npm` fails there. Put the real Node.js directory ahead of
# the shims, but behind evals/bin, so a `gh` beside node never shadows the stand-in. The agent's
# sandbox can read only the directories on PATH, and npm's code is in ../lib, so the install root
# goes on PATH too: without it every `npm` fails with "Cannot find module npm-cli.js".
if node_bin="$(node -p 'process.execPath' 2>/dev/null)"; then
  node_dir="$(dirname "$node_bin")"
  PATH="$node_dir:$(dirname "$node_dir"):$PATH"
fi
# The agent's shell inherits this PATH: a workspace's own settings do not change it. evals/bin/gh
# sends a bare `gh` to the case's stand-in, or fails, so it never reaches the host's client.
export PATH="$root/evals/bin:$PATH"
# A mistaken `npm publish` must not reach npm. The setting is here and not in a fixture's .npmrc,
# because an agent that finds a dead registry in the repository writes its answer about that.
# evals/bin/npm turns off npm's retries, which the runner does not pass on from here: with them a
# refused download hangs for over a minute, and an attempt can time out waiting for it.
export npm_config_registry=http://127.0.0.1:9/
status=0
for plugin in plugins/*/; do
  plugin="${plugin%/}"
  name="$(basename "$plugin")"
  tags=()
  for skill in "$@"; do
    if [ -d "$plugin/skills/$skill" ]; then
      tags+=("$skill")
    fi
  done
  if [ "$#" -gt 0 ] && [ "${#tags[@]}" -eq 0 ]; then
    continue
  fi
  if [ "${EVAL_STOP_EARLY:-}" = 1 ]; then
    python3 scripts/eval-rounds.py --plugin "$plugin" ${tags[@]+"${tags[@]}"} || status=$?
    continue
  fi
  cases=()
  if [ -n "${EVAL_CEILING:-}" ]; then
    EVAL_MODEL=haiku
    EVAL_ABLATION=with-without
    found="$(python3 scripts/ceiling_cases.py "$EVAL_CEILING" "$name" "$@")"
    while IFS= read -r case; do
      if [ -n "$case" ]; then
        cases+=(--case "$case")
      fi
    done <<<"$found"
    if [ "${#cases[@]}" -eq 0 ]; then
      echo "$name: no ceiling case to run on Haiku"
      continue
    fi
  fi
  # Only agent-journaling's cases list stand-in servers, so only its run starts them or grants
  # their tools.
  services=()
  if [ "$name" = agent-journaling ]; then
    services=(--allow-real-servers)
  fi
  tools=(Bash)
  if [ "$name" = agent-journaling ]; then
    tools+=('mcp__plugin_agent-learnings_agent-learnings__*' 'mcp__plugin_agent-blackboard_agent-blackboard__*')
  fi
  # shellcheck disable=SC2086 # EVAL_FLAGS is a list of flags.
  python3 scripts/neutral_cases.py "$plugin" -- claude plugin eval "$plugin" \
    --trust-plugin \
    --scaffold \
    --model "${EVAL_MODEL:-sonnet}" \
    --judge-model "${EVAL_JUDGE_MODEL:-opus}" \
    --concurrency "${EVAL_CONCURRENCY:-6}" \
    --ablation "${EVAL_ABLATION:-none}" \
    --no-publish \
    --keep-temp \
    ${services[@]+"${services[@]}"} \
    --json "$results/latest-$name.json" \
    ${cases[@]+"${cases[@]}"} \
    ${EVAL_FLAGS:-} \
    --allow-tools "${tools[@]}" \
    ${tags[@]+--tag "${tags[@]}"} || status=$?
done
exit "$status"
