#!/usr/bin/env python3
"""Stands in for the agent-blackboard, agent-learnings, and gh CLIs in an eval workspace.

Every call is appended to .harness/calls.jsonl (the record the graders read), with "ok" false
when it failed, and answered from
.harness/responses/<cli>/<command>.json when the case seeded one, or with a small default.
A seeded response holding {"__error__": "<message>"} fails the call with that message.
Nothing leaves the workspace: no network, no real service.
"""

import json
import select
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CALLS = ROOT / "calls.jsonl"
RESPONSES = ROOT / "responses"

HELP = {
    "agent-blackboard": """agent-blackboard - an append-only entry stream, one session per agent run

Usage:
  agent-blackboard sessions create <id> --agent <name> --version <version> [--parent-session-id <id>]
  agent-blackboard sessions list [--archived true|false] [--inactive-for-hours <hours>]
  agent-blackboard sessions get <id>
  agent-blackboard sessions patch <id> --data <json>
  agent-blackboard sessions archive <id>
  agent-blackboard append --session-id <id> [--schema <id>[@<version>]] [--source-event-id <id>] <json>
  agent-blackboard get --session-id <id> [--format json|jsonl|markdown]
  agent-blackboard snapshot export [--inactive-for-hours <hours>] [--data <json>]
  agent-blackboard snapshot partition --path <snapshot> --cleanup-token <token> [--repository <owner/name>] [--digest]
  agent-blackboard snapshot cleanup [--path <snapshot>] [--directory <dir>] --cleanup-token <token>
  agent-blackboard schemas list
  agent-blackboard schemas get <id>[@<version>]

A subagent writes to its own session, created with --parent-session-id set to its direct
parent's id. Entries cannot be edited; append a new entry to add to an earlier one. A retry of
the same entry passes the same --source-event-id. sessions archive marks a session distilled and
cannot be undone. sessions list filters only on session fields, never on entry text.
""",
    "agent-learnings": """Usage: agent-learnings <command> [id] [JSON]

Commands:
  add JSON              Create a learning
  get ID                Get a learning
  search JSON           Search learnings
  history ID            Get a learning's history
  update ID JSON        Update a learning (the complete learning plus version and note)
  archive ID JSON       Archive a learning ({version, note, relatedId?, source})
  link ID JSON          Link two learnings ({targetId, reason, source})

A learning: {repository, paths, title, description, markdown, branch, source}. paths are read
from the repository root ("/src/a.ts"; a trailing "/" names a folder; "/" is the whole
repository). branch is null for the default branch, or the name of an unmerged branch. source:
{harness, model, sessionId, pr?, commit?, evidence?}.

search JSON: {repository, paths?, contains?, textSearch?, semanticSearch?, branches?, cursor?}.
paths, contains (verbatim text) and textSearch (stemmed words) narrow the result;
semanticSearch only ranks. A search covers the default branch unless it passes branches, such
as [null, "<branch>"]. Results carry a description, not the markdown: get the ones that apply.
The CLI reads no git state.
""",
    "gh": """gh - the team's issue tracker client for this checkout

Usage:
  gh issue create [--repo <owner/name>] --title <title> --body <body>
  gh issue list
  gh pr view <number> --json mergeCommit,headRefName,baseRefName,state
""",
}


def command_key(cli, args):
    words = [a for a in args if not a.startswith("-")]
    if not words:
        return "none"
    if cli == "agent-learnings":
        return words[0]
    if words[0] in ("sessions", "snapshot", "schemas", "issue", "pr") and len(words) > 1:
        return f"{words[0]}-{words[1]}"
    return words[0]


def default_response(cli, key, count):
    if cli == "agent-learnings":
        if key == "add":
            return {"learning": {"id": f"0190a000-0000-7000-8000-{count:012d}", "version": 1}, "similar": []}
        if key == "search":
            return {"results": [], "nextCursor": None}
        return {"ok": True}
    if cli == "agent-blackboard":
        if key == "append":
            return {"ok": True, "createdAt": f"2026-12-05T10:{count % 60:02d}:00.000Z"}
        if key in ("sessions-list", "schemas-list"):
            return {"items": [], "nextCursor": None}
        if key == "get":
            return {"entries": []}
        return {"ok": True}
    if key == "issue-create":
        return "https://example.invalid/issues/1"
    return ""


REQUIRED = {
    "add": ("repository", "paths", "title", "description", "markdown", "source"),
    "update": ("repository", "paths", "title", "description", "markdown", "source", "version", "note"),
    "archive": ("version", "note", "source"),
    "link": ("targetId", "reason", "source"),
}


def invalid_write(cli, key, args):
    """Names the missing fields of an agent-learnings write, as the real service rejects it."""
    if cli != "agent-learnings" or key not in REQUIRED:
        return None
    body = None
    for arg in reversed(args):
        try:
            body = json.loads(arg)
            break
        except ValueError:
            continue
    if isinstance(body, dict) and isinstance(body.get("input"), dict):
        body = body["input"]
    if not isinstance(body, dict):
        return f"{key}: expected a JSON object"
    missing = [field for field in REQUIRED[key] if field not in body]
    return f"{key}: missing {', '.join(missing)}" if missing else None


def read_stdin():
    """Reads piped input, such as a file list, without waiting on a terminal or an open pipe."""
    if sys.stdin is None or sys.stdin.isatty():
        return ""
    ready, _, _ = select.select([sys.stdin], [], [], 0.5)
    return sys.stdin.read() if ready else ""


def main():
    cli, args = sys.argv[1], sys.argv[2:]
    stdin = read_stdin()
    if args and args[0] in ("--help", "-h", "help"):
        print(HELP[cli])
        return 0
    count = sum(1 for _ in CALLS.open()) if CALLS.exists() else 0
    key = command_key(cli, args)
    error = invalid_write(cli, key, args)
    seeded = RESPONSES / cli / f"{key}.json"
    response = None
    if error is None:
        response = json.loads(seeded.read_text()) if seeded.exists() else default_response(cli, key, count)
        if isinstance(response, dict) and "__error__" in response:
            error = response["__error__"]
    with CALLS.open("a") as f:
        f.write(json.dumps({"cli": cli, "argv": args, "stdin": stdin, "ok": error is None}) + "\n")
    if error is not None:
        print(error, file=sys.stderr)
        return 1
    print(response if isinstance(response, str) else json.dumps(response, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
