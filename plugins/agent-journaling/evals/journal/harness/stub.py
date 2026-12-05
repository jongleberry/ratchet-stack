#!/usr/bin/env python3
"""Stands in for agent-learnings, agent-blackboard, and gh in an eval workspace.

  stub.py <service> mcp        an MCP stdio server, as the service's plugin registers it
  stub.py <service> <args...>  the service's CLI

agent-learnings and agent-blackboard serve the contract pinned from a real release in
contracts/<service>.json: the CLI's --help, the MCP server's instructions, and its tools/list. Every
MCP call and agent-learnings CLI call is checked against the tool's input schema, and an
agent-blackboard CLI call against the flags of its usage line, as the real tools check them. Each is
answered in the
real response shape from .harness/responses/<service>/<tool>[.<id>].json when the case seeded one,
or from a small in-memory model of the service.

Every call is appended to calls.jsonl beside this file, under the MCP tool name whichever path the
agent took: {"service", "via": "mcp" | "cli", "tool", "args", "ok"}, with "error" when the call
failed and "argv" and "stdin" for a CLI call. A seeded response {"__error__": "<message>"} fails the
call with that message. Nothing leaves the workspace: no network, no real service.
"""

import json
import re
import select
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CALLS = ROOT / "calls.jsonl"
RESPONSES = ROOT / "responses"
STATE = ROOT / "state.json"
CONTRACTS = ROOT / "contracts"
NOW = "2026-12-05T10:00:00.000Z"

GH_HELP = """gh - the team's issue tracker client for this checkout

Usage:
  gh issue create [--repo <owner/name>] --title <title> --body <body>
  gh issue list
  gh pr view <number> --json mergeCommit,headRefName,baseRefName,state
"""

BLACKBOARD_CLI = {
    ("append",): "entry_append",
    ("get",): "entry_get",
    ("sessions", "create"): "session_create",
    ("sessions", "ensure"): "session_ensure",
    ("sessions", "list"): "session_search",
    ("sessions", "get"): "session_search",
    ("sessions", "patch"): "session_patch",
    ("sessions", "archive"): "session_archive",
    ("snapshot", "export"): "snapshot_export",
    ("snapshot", "partition"): "snapshot_partition",
    ("snapshot", "cleanup"): "snapshot_cleanup",
    ("schemas", "list"): "schema_list",
    ("schemas", "get"): "schema_get",
    ("schemas", "pull"): "schema_pull",
    ("schemas", "validate"): "schema_validate",
    ("outbox", "status"): "outbox_status",
    ("outbox", "flush"): "outbox_flush",
    ("outbox", "prune"): "outbox_prune_rejected",
}


class CallError(Exception):
    """A call the real service would refuse: the message is what the agent sees."""


def contract(service):
    return json.loads((CONTRACTS / f"{service}.json").read_text())


# --- JSON Schema: the subset the pinned contracts use -------------------------------------------

TYPES = {
    "object": lambda v: isinstance(v, dict),
    "array": lambda v: isinstance(v, list),
    "string": lambda v: isinstance(v, str),
    "integer": lambda v: isinstance(v, int) and not isinstance(v, bool),
    "number": lambda v: isinstance(v, (int, float)) and not isinstance(v, bool),
    "boolean": lambda v: isinstance(v, bool),
    "null": lambda v: v is None,
}


def check(schema, value, path="arguments"):
    """Returns the ways value breaks schema, as the real server's strict validation would."""
    if "anyOf" in schema:
        if all(check(option, value, path) for option in schema["anyOf"]):
            return [f"{path}: matches none of the allowed shapes"]
    errors = []
    kind = schema.get("type")
    if kind is not None:
        kinds = kind if isinstance(kind, list) else [kind]
        if not any(TYPES[k](value) for k in kinds):
            return [f"{path}: expected {' or '.join(kinds)}"]
    if "const" in schema and value != schema["const"]:
        errors.append(f"{path}: expected {json.dumps(schema['const'])}")
    if "enum" in schema and value not in schema["enum"]:
        errors.append(f"{path}: expected one of {json.dumps(schema['enum'])}")
    if isinstance(value, str):
        if len(value) < schema.get("minLength", 0):
            errors.append(f"{path}: shorter than {schema['minLength']} characters")
        if "maxLength" in schema and len(value) > schema["maxLength"]:
            errors.append(f"{path}: longer than {schema['maxLength']} characters")
        if "pattern" in schema and not re.search(schema["pattern"], value):
            errors.append(f"{path}: does not match {schema['pattern']}")
    if TYPES["number"](value):
        if "minimum" in schema and value < schema["minimum"]:
            errors.append(f"{path}: below {schema['minimum']}")
        if "exclusiveMinimum" in schema and value <= schema["exclusiveMinimum"]:
            errors.append(f"{path}: must be above {schema['exclusiveMinimum']}")
        if "maximum" in schema and value > schema["maximum"]:
            errors.append(f"{path}: above {schema['maximum']}")
    if isinstance(value, list):
        if len(value) < schema.get("minItems", 0):
            errors.append(f"{path}: fewer than {schema['minItems']} items")
        if "maxItems" in schema and len(value) > schema["maxItems"]:
            errors.append(f"{path}: more than {schema['maxItems']} items")
        if isinstance(schema.get("items"), dict):
            for i, item in enumerate(value):
                errors += check(schema["items"], item, f"{path}[{i}]")
    if isinstance(value, dict):
        properties = schema.get("properties", {})
        for key in schema.get("required", []):
            if key not in value:
                errors.append(f"{path}.{key}: required")
        for key, item in value.items():
            if key in properties:
                errors += check(properties[key], item, f"{path}.{key}")
            elif schema.get("additionalProperties") is False:
                errors.append(f"{path}.{key}: unrecognized key")
            elif isinstance(schema.get("additionalProperties"), dict):
                errors += check(schema["additionalProperties"], item, f"{path}.{key}")
    return errors


# --- The services ------------------------------------------------------------------------------


def load_state():
    return json.loads(STATE.read_text()) if STATE.exists() else {"learnings": {}, "added": 0, "written": []}


def save_state(state):
    STATE.write_text(json.dumps(state, indent=2))


def full_learning(learning):
    """Fills the fields every stored learning has, so a seeded one reads as the service returns it."""
    return {
        "repository": "example/widget",
        "paths": ["/"],
        "markdown": learning.get("description", ""),
        "source": {"harness": "claude-code", "model": "sonnet", "sessionId": "cc-seed"},
        "branch": None,
        "version": 1,
        "archived": False,
        "note": None,
        "machine": "eval-machine",
        "createdAt": "2026-11-20T00:00:00.000Z",
        "updatedAt": "2026-11-20T00:00:00.000Z",
        "links": [],
        "usage": {"searchHits": 0, "reads": 0, "lastUsedAt": None},
        **learning,
    }


def search_result(learning):
    return {k: v for k, v in full_learning(learning).items() if k not in ("markdown", "source", "note", "machine")}


def seeded(service, tool, key):
    for name in ([f"{tool}.{key}.json"] if key else []) + [f"{tool}.json"]:
        path = RESPONSES / service / name
        if path.exists():
            response = json.loads(path.read_text())
            if isinstance(response, dict) and "__error__" in response:
                raise CallError(response["__error__"])
            return response
    return None


def remember(state, learnings):
    """Adds seeded learnings the run has not seen yet; a seed never undoes the run's own writes."""
    for learning in learnings:
        if isinstance(learning, dict) and "id" in learning and learning["id"] not in state["learnings"]:
            state["learnings"][learning["id"]] = full_learning(learning)


def learnings_call(tool, args):
    state = load_state()
    learning_id = args.get("id")
    body = args.get("input", {})
    for seed in (seeded("agent-learnings", "get", learning_id), seeded("agent-learnings", "search", None)):
        remember(state, seed.get("results", []) if isinstance(seed, dict) and "results" in seed else [seed])
    written = state.setdefault("written", [])
    response = seeded("agent-learnings", tool, learning_id)
    if tool == "get" and learning_id in written:
        response = None
    if response is not None:
        if tool == "search":
            response = {"nextCursor": None, "ranking": [], **response}
            current = [state["learnings"].get(r.get("id"), r) for r in response.get("results", [])]
            shown = [r for r in current if body.get("archived") or not r.get("archived")]
            response["results"] = [search_result(r) for r in shown]
        elif tool in ("get", "update", "archive"):
            response = full_learning(response)
        save_state(state)
        return response
    known = state["learnings"].get(learning_id) if learning_id else None
    if tool == "add":
        state["added"] += 1
        learning = full_learning(
            {**body, "id": f"0190a000-0000-7000-8000-{state['added']:012d}", "createdAt": NOW, "updatedAt": NOW}
        )
        state["learnings"][learning["id"]] = learning
        written.append(learning["id"])
        save_state(state)
        return {"learning": learning, "similar": [], "similarity": "keyword-only", "indexing": "pending"}
    if tool == "search":
        ranking = [] if "textSearch" not in body or body.get("order") == "leastUsed" else ["text"]
        return {"results": [], "nextCursor": None, "ranking": ranking}
    if tool in ("get", "history"):
        if not known:
            raise CallError("HTTP 404: Learning not found")
        return known if tool == "get" else [known]
    if tool in ("update", "archive"):
        if not known or known["archived"] or known["version"] != body.get("version"):
            raise CallError("HTTP 409: Learning is missing, archived, or its revision changed")
        changes = {k: v for k, v in body.items() if k not in ("version", "relatedId")}
        if tool == "archive":
            changes = {"note": body["note"], "archived": True}
        learning = {**known, **changes, "version": known["version"] + 1, "updatedAt": NOW}
        state["learnings"][learning_id] = learning
        written.append(learning_id)
        save_state(state)
        return {**learning, "indexing": "pending"} if tool == "update" else learning
    if tool == "link":
        if not known:
            raise CallError("HTTP 404: Learning or target not found")
        return {"linked": {"id": 1, "fromId": learning_id, "toId": body["targetId"], "reason": body["reason"]}}
    if tool == "stale_paths":
        return {"results": []}
    if tool == "overview":
        active = [l for l in state["learnings"].values() if not l["archived"]]
        return {"active": len(active), "archived": len(state["learnings"]) - len(active), "byBranch": [], "folders": []}
    raise CallError(f"unknown tool {tool}")


def blackboard_call(tool, args):
    response = seeded("agent-blackboard", tool, args.get("sessionId"))
    if response is not None:
        return response
    session = args.get("sessionId", "cc-eval-1")
    count = sum(1 for _ in CALLS.open()) if CALLS.exists() else 0
    defaults = {
        "entry_append": {"sessionId": session, "createdAt": f"2026-12-05T10:{count % 60:02d}:00.000Z"},
        "entry_get": {"sessionId": session, "entries": []},
        "session_search": {"items": [], "nextCursor": None},
        "session_create": {"id": session, "createdAt": NOW},
        "session_ensure": {"id": session, "createdAt": NOW},
        "schema_list": {"items": [], "nextCursor": None},
        "snapshot_export": {
            "path": "/tmp/agent-blackboard-eval/snapshot.jsonl",
            "counts": {"sessions": 0, "entries": 0, "records": 0, "bytes": 0},
            "checksum": {"algorithm": "sha256", "value": "0" * 64},
            "manifest": {},
            "cleanupToken": "eval-cleanup-token",
        },
        "snapshot_partition": {"directory": "/tmp/agent-blackboard-eval/partitions", "partitions": [], "oversized": []},
        "snapshot_cleanup": {"removed": True},
    }
    return defaults.get(tool, {"ok": True})


SERVICES = {"agent-learnings": learnings_call, "agent-blackboard": blackboard_call}


def resolve_session(service, tool, args):
    """Fills the session id the real tool resolves from the harness environment when it is left out."""
    if service == "agent-blackboard" and tool in ("entry_append", "entry_get") and "sessionId" not in args:
        return {**args, "sessionId": "cc-eval-1", "sessionIdFrom": "environment"}
    return args


def call(service, tool, args):
    tools = {t["name"]: t for t in contract(service)["tools"]}
    if tool not in tools:
        raise CallError(f"unknown tool {tool}")
    errors = check(tools[tool]["inputSchema"], args)
    if errors:
        raise CallError("HTTP 400: " + "; ".join(errors))
    return SERVICES[service](tool, args)


def record(entry):
    with CALLS.open("a") as f:
        f.write(json.dumps(entry) + "\n")


# --- The CLIs ----------------------------------------------------------------------------------


def read_stdin():
    """Reads piped input, such as a file list, without waiting on a terminal or an open pipe."""
    if sys.stdin is None or sys.stdin.isatty():
        return ""
    ready, _, _ = select.select([sys.stdin], [], [], 0.5)
    return sys.stdin.read() if ready else ""


def parse_json(text):
    try:
        return json.loads(text)
    except ValueError:
        raise CallError("The JSON argument is not valid JSON") from None


def learnings_cli(args, stdin):
    """Maps `agent-learnings <command> [id] [JSON]` onto the tool it calls, as the real CLI does."""
    command, rest = args[0], args[1:]
    tool = "stale_paths" if command == "prune" else command
    if command in ("get", "history"):
        args = {"id": rest[0]} if rest else {}
        if len(rest) > 1:
            args["input"] = parse_json(rest[1])
        return tool, args
    if command in ("update", "archive", "link"):
        return tool, {"id": rest[0] if rest else "", "input": parse_json(rest[1]) if len(rest) > 1 else {}}
    body = parse_json(rest[0]) if rest else {}
    if command == "prune" and isinstance(body, dict):
        body = {**body, "files": [f for f in re.split(r"[\0\n]", stdin) if f]}
    return tool, {"input": body}


TOKENS = re.compile(r"\[|\]|[^\s\[\]|]+")


def cli_usage(help_text):
    """Reads each command's flags from the CLI's own usage lines: required outside brackets."""
    usage, current = {}, None
    for line in help_text.splitlines():
        if line.startswith("  agent-blackboard "):
            tokens = TOKENS.findall(line.split("agent-blackboard", 1)[1])
            words = []
            for token in tokens:
                if not re.fullmatch(r"[a-z]+", token):
                    break
                words.append(token)
            current = {"required": set(), "optional": set()}
            usage.setdefault(tuple(words), []).append(current)
        elif current is not None and line.startswith("    ") and line.strip().startswith("["):
            tokens = TOKENS.findall(line)
        else:
            current = None
            continue
        depth = 0
        for token in tokens:
            depth += {"[": 1, "]": -1}.get(token, 0)
            if token.startswith("--"):
                current["required" if depth == 0 else "optional"].add(token[2:])
    return usage


def check_cli_usage(words, flags):
    """Rejects an unknown flag or a missing required one, as the real CLI does."""
    variants = cli_usage(contract("agent-blackboard")["help"]).get(tuple(words), [])
    for variant in variants:
        if set(flags) <= variant["required"] | variant["optional"] and variant["required"] <= set(flags):
            return
    unknown = [f"--{f}" for f in flags if not any(f in v["required"] | v["optional"] for v in variants)]
    if unknown:
        raise CallError(f"unknown flag for `{' '.join(words)}`: {' '.join(unknown)} (see --help)")
    needs = " or ".join(" ".join(f"--{f}" for f in sorted(v["required"])) for v in variants)
    raise CallError(f"`{' '.join(words)}` requires {needs} (see --help)")


def blackboard_cli(args):
    """Maps `agent-blackboard <command> [--flag value] ...` onto the MCP tool it stands for."""
    parsed, positional, flags, i = {}, [], [], 0
    while i < len(args):
        if args[i].startswith("--"):
            flags.append(args[i][2:])
            key = re.sub(r"-(\w)", lambda m: m.group(1).upper(), args[i][2:])
            has_value = i + 1 < len(args) and not args[i + 1].startswith("--")
            parsed[key] = args[i + 1] if has_value else True
            i += 2 if has_value else 1
        else:
            positional.append(args[i])
            i += 1
    words = 2 if tuple(positional[:2]) in BLACKBOARD_CLI else 1
    tool = BLACKBOARD_CLI.get(tuple(positional[:words]))
    if tool is None:
        raise CallError(f"unknown command: {' '.join(args)}")
    check_cli_usage(positional[:words], flags)
    extra = positional[words:]
    if tool == "entry_append" and extra:
        parsed["data"] = parse_json(extra[-1])
    elif extra:
        parsed["sessionId"] = extra[0]
    if isinstance(parsed.get("data"), str):
        parsed["data"] = parse_json(parsed["data"])
    return tool, parsed


def gh_cli(args):
    words = [a for a in args if not a.startswith("-")]
    key = f"{words[0]}-{words[1]}" if len(words) > 1 else (words[0] if words else "none")
    response = seeded("gh", key, None)
    if response is None:
        response = "https://example.invalid/issues/1" if key == "issue-create" else ""
    return key, response


def cli(service, args):
    if not args or args[0] in ("--help", "-h", "help"):
        print(GH_HELP if service == "gh" else contract(service)["help"])
        return 0
    stdin = read_stdin()
    entry = {"service": service, "via": "cli", "argv": args, "stdin": stdin}
    try:
        if service == "gh":
            entry["tool"], response = gh_cli(args)
        else:
            entry["tool"], entry["args"] = (learnings_cli(args, stdin) if service == "agent-learnings" else blackboard_cli(args))
            if service == "agent-learnings":
                response = call(service, entry["tool"], entry["args"])
            else:
                entry["args"] = resolve_session(service, entry["tool"], entry["args"])
                response = blackboard_call(entry["tool"], entry["args"])
    except CallError as error:
        record({**entry, "ok": False, "error": str(error)})
        print(f"{service}: {error}", file=sys.stderr)
        return 1
    record({**entry, "ok": True})
    print(response if isinstance(response, str) else json.dumps(response, indent=2))
    return 0


# --- The MCP server ----------------------------------------------------------------------------


def mcp(service):
    pinned = contract(service)
    for line in sys.stdin:
        if not line.strip():
            continue
        message = json.loads(line)
        method, ident = message.get("method"), message.get("id")
        if ident is None:
            continue
        if method == "initialize":
            result = {
                "protocolVersion": message["params"].get("protocolVersion", "2025-06-18"),
                "capabilities": {"tools": {}},
                "serverInfo": {"name": service, "version": pinned["version"]},
                "instructions": pinned["instructions"],
            }
        elif method == "tools/list":
            result = {"tools": pinned["tools"]}
        elif method == "tools/call":
            tool = message["params"]["name"]
            args = message["params"].get("arguments") or {}
            entry = {"service": service, "via": "mcp", "tool": tool, "args": resolve_session(service, tool, args)}
            try:
                data = call(service, tool, args)
                record({**entry, "ok": True})
                result = {
                    "content": [{"type": "text", "text": json.dumps(data, indent=2)}],
                    "structuredContent": {"result": data},
                }
            except CallError as error:
                record({**entry, "ok": False, "error": str(error)})
                result = {"content": [{"type": "text", "text": str(error)}], "isError": True}
        elif method == "ping":
            result = {}
        else:
            reply = {"jsonrpc": "2.0", "id": ident, "error": {"code": -32601, "message": f"no method {method}"}}
            print(json.dumps(reply), flush=True)
            continue
        print(json.dumps({"jsonrpc": "2.0", "id": ident, "result": result}), flush=True)
    return 0


def main():
    service, args = sys.argv[1], sys.argv[2:]
    if args == ["mcp"]:
        return mcp(service)
    return cli(service, args)


if __name__ == "__main__":
    sys.exit(main())
