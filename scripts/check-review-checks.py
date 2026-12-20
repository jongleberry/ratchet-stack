#!/usr/bin/env python3
"""Fails when a review check would not load in code-reviewer.

A review check is `plugins/<plugin>/skills/<skill>/review-checks/<name>.md`. code-reviewer skips a
file it cannot parse, without failing the review, so a broken check is silently never offered.
Its loader (`src/review/targets.mts` in code-reviewer, as of 2026-12) requires YAML frontmatter
that is a mapping with only `name` and `when`, `name` matching `[a-z][a-z0-9-]*`, a non-empty
`when`, and a body that is one non-empty paragraph of at most 500 characters (code points).

This check holds the frontmatter to a subset of YAML it can read without a parser: each key on
one line, and `when` either quoted or a plain scalar with no `: `, ` #`, or leading indicator. A
plain value with `: ` inside, such as "type: ignore", is what YAML rejects. The file name must
equal `name`. Only files git tracks count.
"""

import re
import subprocess
import sys
from pathlib import Path

MAX_BODY = 500
NAME = re.compile(r"[a-z][a-z0-9-]*")
FRONTMATTER = re.compile(r"---\r?\n(.*?)\r?\n---\r?\n?(.*)", re.S)
LINE = re.compile(r"([A-Za-z_][\w-]*):(?: (.*))?")
INDICATORS = set("-?:,[]{}#&*!|>'\"%@`")
# Plain scalars the YAML 1.2 core schema reads as null, a boolean, or a number, not a string.
NOT_A_STRING = re.compile(
    r"~|null|Null|NULL|true|True|TRUE|false|False|FALSE"
    r"|[-+]?(?:[0-9]+|0o[0-7]+|0x[0-9a-fA-F]+)"
    r"|[-+]?(?:\.[0-9]+|[0-9]+(?:\.[0-9]*)?)(?:[eE][-+]?[0-9]+)?"
    r"|[-+]?\.(?:inf|Inf|INF)|\.(?:nan|NaN|NAN)"
)
# The escapes YAML allows in a double-quoted scalar.
DOUBLE_QUOTED = re.compile(r'"(?:[^"\\]|\\(?:[0abtnvfre "/\\N_LP\t]|x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|U[0-9a-fA-F]{8}))*"')


def tracked(root):
    out = subprocess.run(
        ["git", "ls-files", "--", ":(glob)plugins/*/skills/*/review-checks/*.md"],
        cwd=root,
        capture_output=True,
        text=True,
        check=True,
    )
    return out.stdout.split()


def value_problem(value):
    """Why `value` is not a YAML string this check can vouch for, or None."""
    if value == "":
        return "is empty"
    if value[0] == "'":
        if not re.fullmatch(r"'(?:[^']|'')*'", value):
            return "is a single-quoted string that is not closed, or has an unescaped quote"
        return "is empty" if not value[1:-1].strip() else None
    if value[0] == '"':
        if not DOUBLE_QUOTED.fullmatch(value):
            return "is a double-quoted string that is not closed, or has an unescaped quote or an escape YAML rejects"
        return "is empty" if not value[1:-1].strip() else None
    if NOT_A_STRING.fullmatch(value):
        return "is read as null, a boolean, or a number, not a string; quote it"
    if value[0] in INDICATORS:
        return f"starts with {value[0]!r}; quote it"
    if ": " in value or value.endswith(":"):
        return "has ': ' inside a plain value, which YAML reads as a mapping; quote it"
    if " #" in value:
        return "has ' #' inside a plain value, which YAML reads as a comment; quote it"
    return None


def problems(path, text):
    match = FRONTMATTER.fullmatch(text)
    if match is None:
        return ["does not begin with YAML frontmatter between --- lines"]
    meta, body = match.groups()
    found = {}
    out = []
    for line in meta.splitlines():
        if not line.strip():
            continue
        parsed = LINE.fullmatch(line)
        if parsed is None:
            out.append(f"frontmatter line {line!r} is not `key: value` on one line")
            continue
        key, value = parsed.group(1), (parsed.group(2) or "").strip()
        if key not in ("name", "when"):
            out.append(f"unknown frontmatter key {key!r}; only name and when are allowed")
        elif key in found:
            out.append(f"frontmatter key {key!r} appears twice")
        else:
            found[key] = value
    for key in ("name", "when"):
        if key not in found:
            out.append(f"frontmatter has no {key}")
    if "when" in found:
        problem = value_problem(found["when"])
        if problem:
            out.append(f"when {problem}")
    if "name" in found:
        name = found["name"]
        if len(name) >= 2 and name[0] == name[-1] and name[0] in "'\"":
            name = name[1:-1]
        if not NAME.fullmatch(name):
            out.append(f"name {name!r} must match [a-z][a-z0-9-]*")
        elif name != Path(path).stem:
            out.append(f"name {name!r} differs from the file name {Path(path).stem!r}")
    body = body.strip()
    if not body:
        out.append("body is empty")
    elif re.search(r"\n\s*\n", body):
        out.append("body must be one paragraph")
    elif len(body) > MAX_BODY:
        out.append(f"body is {len(body)} characters; code-reviewer ignores a check over {MAX_BODY}")
    return out


def check(root):
    errors = []
    for path in tracked(root):
        text = (Path(root) / path).read_text(encoding="utf-8")
        errors += [f"{path}: {problem}" for problem in problems(path, text)]
    return errors


def main(argv):
    root = argv[1] if len(argv) > 1 else Path(__file__).resolve().parents[1]
    errors = check(root)
    for error in errors:
        print(f"::error::{error}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
