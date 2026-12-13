#!/usr/bin/env bash
# Pins the contract the stubs serve: each tool's own `--help` and its MCP server's instructions and
# tools/list, read from a published release, so the stubs never drift into a hand-written summary.
# Usage: pin-contracts.sh agent-learnings@0.2.1 agent-blackboard@0.10.1
# Needs pnpm and the npm registry. Writes contracts/<name>.json next to this script; commit them, and
# name the new versions in the pull request description, because a new contract can move scores.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$here/contracts"
for spec in "$@"; do
  name="${spec%@*}"
  version="${spec##*@}"
  tmp="$(mktemp -d)"
  pnpm dlx "$spec" --help >"$tmp/help.txt"
  printf '%s\n' \
    '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"pin-contracts","version":"1"}}}' \
    '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
    '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' |
    env AGENT_LEARNINGS_URL=http://127.0.0.1:9 AGENT_LEARNINGS_TOKEN=pin-contracts-placeholder-token \
      AGENT_BLACKBOARD_URL=http://127.0.0.1:9 AGENT_BLACKBOARD_TOKEN=pin-contracts-placeholder-token \
      timeout 60 pnpm dlx "$spec" mcp >"$tmp/mcp.jsonl"
  python3 - "$name" "$version" "$tmp" "$here/contracts/$name.json" <<'PY'
import json, sys
name, version, tmp, out = sys.argv[1:]
replies = {}
for line in open(f"{tmp}/mcp.jsonl"):
    line = line.strip()
    if line.startswith("{"):
        message = json.loads(line)
        replies[message.get("id")] = message
contract = {
    "package": name,
    "version": version,
    "help": open(f"{tmp}/help.txt").read(),
    "instructions": replies[1]["result"].get("instructions", ""),
    "tools": [
        {key: tool[key] for key in ("name", "description", "inputSchema") if key in tool}
        for tool in replies[2]["result"]["tools"]
    ],
}
with open(out, "w") as f:
    json.dump(contract, f, indent=2)
    f.write("\n")
print(f"{out}: {name}@{version}, {len(contract['tools'])} tools")
PY
  rm -rf "$tmp"
done
