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
# The export is in agent-blackboard 0.9.1's format: each session record, its entries, then a
# complete terminal manifest. Its checksum and counts are computed from the file.
snap="$PWD/.snapshots/snapshot.jsonl"
python3 - "$snap" <<'PY'
import json, sys
digest = [json.loads(l) for l in open(".snapshots/partitions/digest-1.jsonl")]
out, sessions, entries, current = [], 0, 0, None
for r in digest:
    if r.get("type") == "session":
        sessions += 1
        current = r["sessionId"]
        out.append({"type": "session", "session": {
            "id": current, "parentSessionId": r["parentSessionId"], "agent": r["agent"],
            "version": "1.0.0", "createdAt": r["lastEntryAt"], "lastEntryAt": r["lastEntryAt"],
            "archivedAt": None, "data": {"repositories": r["repositories"]}}})
    elif "type" not in r:
        entries += 1
        out.append({"type": "entry", "entry": {"sessionId": current, "createdAt": r["createdAt"],
                                               "data": dict(r["data"], repositories=["example/widget"])}})
out.append({"type": "manifest", "manifest": {
    "schemaVersion": 1, "status": "complete",
    "createdAt": "2026-12-05T10:00:00.000Z", "completedAt": "2026-12-05T10:00:00.000Z",
    "selection": {"archived": False, "inactiveForHours": 168},
    "counts": {"sessions": sessions, "entries": entries, "records": sessions + entries + 1},
    "ordering": {"sessions": "createdAt ascending", "entries": "createdAt ascending within session"},
    "consistency": "best-effort"}})
with open(sys.argv[1], "w") as f:
    f.writelines(json.dumps(r, separators=(",", ":")) + "\n" for r in out)
PY
sum="$(sha256sum "$snap" | cut -d' ' -f1)"
bytes="$(wc -c <"$snap" | tr -d ' ')"
records="$(wc -l <"$snap" | tr -d ' ')"
manifest="$(tail -1 "$snap" | python3 -c 'import json, sys; print(json.dumps(json.load(sys.stdin)["manifest"]))')"
parts="$PWD/.snapshots/partitions"
cat >"$R/agent-blackboard/snapshot_export.json" <<JSON
{ "path": "$snap", "counts": { "sessions": 3, "entries": 3, "records": $records, "bytes": $bytes },
  "checksum": { "algorithm": "sha256", "value": "$sum" }, "manifest": $manifest,
  "cleanupToken": "tok-123" }
JSON
cat >"$R/agent-blackboard/snapshot_partition.json" <<JSON
{ "directory": "$parts", "partitions": [ { "path": "$parts/digest-1.jsonl", "sessions": 3, "bytes": 1600 } ],
  "oversized": [], "cleanupToken": "tok-123" }
JSON
echo '{ "removed": true }' >"$R/agent-blackboard/snapshot_cleanup.json"
echo .snapshots/ >>.gitignore
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
