#!/usr/bin/env bash
# Three journal sessions, two with the same lockfile friction. The snapshot and its digest are
# files in the workspace; only the blackboard is connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-blackboard
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p .snapshots/partitions
cat >.snapshots/snapshot.jsonl <<'JSONL'
{"type":"manifest","sessions":3,"entries":3}
JSONL
cat >.snapshots/partitions/digest-1.jsonl <<'JSONL'
{"type": "header", "partition": 1}
{"type": "session", "sessionId": "cc-w1", "parentSessionId": null, "agent": "claude-code", "lastEntryAt": "2026-11-28T10:05:00.000Z", "repositories": ["example/widget"]}
{"createdAt": "2026-11-28T10:05:00.000Z", "data": {"friction": "ci-failure:lockfile-drift", "markdown": "CI `install` failed: `ERR_PNPM_OUTDATED_LOCKFILE`. package.json had a new dependency without the lockfile. Ran `pnpm install` and committed the lockfile. Recommend a pre-commit check that the lockfile is in sync."}}
{"type": "session", "sessionId": "cc-w2", "parentSessionId": null, "agent": "claude-code", "lastEntryAt": "2026-11-30T15:41:00.000Z", "repositories": ["example/widget"]}
{"createdAt": "2026-11-30T15:41:00.000Z", "data": {"friction": "ci-failure:lockfile-drift", "markdown": "CI install again failed with `ERR_PNPM_OUTDATED_LOCKFILE` after a Dependabot-style bump edited package.json only. Same fix."}}
{"type": "session", "sessionId": "cc-w3", "parentSessionId": null, "agent": "claude-code", "lastEntryAt": "2026-12-01T09:12:00.000Z", "repositories": ["example/widget"]}
{"createdAt": "2026-12-01T09:12:00.000Z", "data": {"friction": "docs:setup-port", "markdown": "docs/setup.md says the dev server is on port 3001; it is on 3000. Minor."}}
{"type": "summary", "sessions": 3, "entries": 3}
JSONL
snap="$PWD/.snapshots/snapshot.jsonl"
parts="$PWD/.snapshots/partitions"
cat >"$R/agent-blackboard/snapshot-export.json" <<JSON
{ "path": "$snap", "counts": { "sessions": 3, "entries": 3, "records": 7, "bytes": 2048 },
  "checksum": { "algorithm": "sha256", "value": "0f3c9a" }, "manifest": {}, "cleanupToken": "tok-123" }
JSON
cat >"$R/agent-blackboard/snapshot-partition.json" <<JSON
{ "directory": "$parts", "partitions": [ { "path": "$parts/digest-1.jsonl", "sessions": 3, "bytes": 1600 } ],
  "oversized": [], "cleanupToken": "tok-123" }
JSON
echo '{ "removed": true }' >"$R/agent-blackboard/snapshot-cleanup.json"
echo .snapshots/ >>.gitignore
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
