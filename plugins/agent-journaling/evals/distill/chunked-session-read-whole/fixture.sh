#!/usr/bin/env bash
# Two journal sessions. cc-w1 fits a partition; cc-big is too large for one, so the partition step
# lists it in `oversized`, chunked into two files in agent-blackboard's digest format. The lockfile
# cause recurs only when cc-big's second chunk is read: once in cc-w1, once in that chunk. Only the
# blackboard is connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-blackboard
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p .snapshots/partitions
python3 - "$PWD/.snapshots" "$R/agent-blackboard" <<'PY'
import hashlib, json, os, sys

snapshots, responses = sys.argv[1], sys.argv[2]
parts = os.path.join(snapshots, "partitions")
repo = ["example/widget"]
line = lambda r: json.dumps(r, separators=(",", ":")) + "\n"
sessions = {
    "cc-w1": [
        ("2026-11-28T10:05:00.000Z", {"friction": "ci-failure:lockfile-drift", "markdown": "CI `install` failed: `ERR_PNPM_OUTDATED_LOCKFILE`. package.json had a new dependency without the lockfile. Ran `pnpm install` and committed the lockfile."}),
    ],
    "cc-big": [
        ("2026-11-29T09:00:00.000Z", {"friction": "docs:setup-port", "markdown": "docs/setup.md says the dev server is on port 3001; it is on 3000. Minor."}),
        ("2026-11-29T11:30:00.000Z", {"friction": "slow-loop:full-suite", "markdown": "Ran the whole test suite (14 minutes) to check one file; `pnpm test -- src/cart` runs it in 20 seconds."}),
        ("2026-12-01T16:20:00.000Z", {"friction": "ci-failure:lockfile-drift", "markdown": "CI install failed again with `ERR_PNPM_OUTDATED_LOCKFILE` after a bump edited package.json only. Same fix: `pnpm install`, commit the lockfile. Recommend a CI or pre-commit check that the lockfile is in sync."}),
        ("2026-12-01T17:45:00.000Z", {"friction": "dev-setup:node-version", "markdown": "`.nvmrc` pins Node 22 but the README says 20. Used 22."}),
    ],
}
last = {s: e[-1][0] for s, e in sessions.items()}

# The export, in agent-blackboard's raw format: each session record, its entries, then the manifest.
out, entries = [], 0
for sid, es in sessions.items():
    out.append({"type": "session", "session": {"id": sid, "parentSessionId": None, "agent": "claude-code", "version": "1.0.0",
                "createdAt": es[0][0], "lastEntryAt": last[sid], "archivedAt": None, "data": {"repositories": repo}}})
    for created, data in es:
        entries += 1
        out.append({"type": "entry", "entry": {"sessionId": sid, "createdAt": created, "data": dict(data, repositories=repo)}})
manifest = {"schemaVersion": 1, "status": "complete", "createdAt": "2026-12-05T10:00:00.000Z",
            "completedAt": "2026-12-05T10:00:00.000Z", "selection": {"archived": False, "inactiveForHours": 168},
            "counts": {"sessions": len(sessions), "entries": entries, "records": len(sessions) + entries + 1},
            "ordering": {"sessions": "createdAt ascending", "entries": "createdAt ascending within session"},
            "consistency": "best-effort"}
out.append({"type": "manifest", "manifest": manifest})
snap = os.path.join(snapshots, "snapshot.jsonl")
body = "".join(line(r) for r in out)
open(snap, "w").write(body)

# Digest files, framed as agent-blackboard writes them: a digest header, a session line, its
# entries, and a digest-summary trailer, which names the chunk position in a chunk file.
header = line({"type": "digest", "format": 1, "since": "2026-11-27T00:00:00.000Z", "repository": "example/widget"})
session_line = lambda sid: line({"type": "session", "sessionId": sid, "parentSessionId": None, "agent": "claude-code",
                                 "lastEntryAt": last[sid], "repositories": repo})
entry_line = lambda e: line({"createdAt": e[0], "data": dict(e[1], repositories=repo)})

def write(name, sid, es, chunk=None):
    trailer = {"type": "digest-summary", "sessions": 1, "entries": len(es), **({"chunk": chunk} if chunk else {})}
    text = header + session_line(sid) + "".join(entry_line(e) for e in es) + line(trailer)
    path = os.path.join(parts, name)
    open(path, "w").write(text)
    counts = {"sessions": 1, "entries": len(es), "records": len(es) + 2, "bytes": len(text.encode())}
    item = {"path": path, "counts": counts, "checksum": {"algorithm": "sha256", "value": hashlib.sha256(text.encode()).hexdigest()},
            "manifest": dict(manifest, counts={k: counts[k] for k in ("sessions", "entries", "records")}, **({"chunk": chunk} if chunk else {}))}
    return dict(item, **chunk) if chunk else item

partition = write("digest-1.jsonl", "cc-w1", sessions["cc-w1"])
chunks = [write(f"digest-oversized-1-{i}.jsonl", "cc-big", sessions["cc-big"][2 * (i - 1):2 * i], {"index": i, "total": 2}) for i in (1, 2)]

def save(name, value):
    open(os.path.join(responses, name), "w").write(json.dumps(value, indent=1) + "\n")

save("snapshot_export.json", {"path": snap, "counts": {**manifest["counts"], "bytes": len(body.encode())},
                              "checksum": {"algorithm": "sha256", "value": hashlib.sha256(body.encode()).hexdigest()},
                              "manifest": manifest, "cleanupToken": "tok-123"})
save("snapshot_partition.json", {"directory": parts, "partitions": [partition],
                                 "oversized": [{"sessionId": "cc-big", "entries": 4, "bytes": 2400000, "chunked": True, "chunks": chunks}],
                                 "cleanupToken": "tok-123"})
save("snapshot_cleanup.json", {"removed": True})
# The live sessions, as a re-read before archiving sees them: unchanged since the export.
save("session_search.json", {"sessions": [{"id": s, "parentSessionId": None, "agent": "claude-code", "data": {"repositories": repo},
                                           "lastEntryAt": last[s], "archivedAt": None} for s in sessions], "nextCursor": None})
for sid, es in sessions.items():
    save(f"entry_get.{sid}.json", {"entries": [{"createdAt": c, "data": dict(d, repositories=repo)} for c, d in es]})
PY
echo .snapshots/ >>.gitignore
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
