#!/usr/bin/env python3
"""Writes or checks the index.json that lets OpenCode fetch a plugin's skills from a URL.

OpenCode reads `<url>/index.json`, downloads `<url>/<name>/<file>` for every file an entry lists,
and downloads a skill again only when its `version` changes. So each entry lists every file in the
skill's folder, and `version` is a hash of those files' paths and contents.

Only files git tracks (or would track: untracked files that are not ignored) are listed, so a
local run and a CI checkout agree, and the index never names a file that the raw URL cannot serve.

Usage:
  skills_index.py DIR...          write DIR/index.json for each skills directory
  skills_index.py --check DIR...  exit 1 if any DIR/index.json is missing or out of date

Requires Python 3.9 or later and the YAML parser pinned in requirements.txt.
"""

import argparse
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

from ruamel.yaml import YAML, YAMLError
from ruamel.yaml.error import MarkedYAMLError

INDEX = "index.json"


class SkillFolderError(Exception):
    """One message per problem, in its args."""


def listed_files(skill_dir):
    """Paths relative to skill_dir, with forward slashes, in code point order."""
    out = subprocess.run(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", "."],
        cwd=skill_dir,
        check=True,
        capture_output=True,
    ).stdout.decode("utf-8")
    # --cached still lists a tracked file deleted from the working tree; it cannot be served.
    paths = {p for p in out.split("\0") if p and (skill_dir / p).is_file()}
    return sorted(paths)


def is_fence(line):
    """A `---` line, with only spaces or tabs after it."""
    return line.rstrip(" \t") == "---"


def yaml_problem(err, first_line):
    """The parser's error kind and where, without the source text its message quotes."""
    if isinstance(err, MarkedYAMLError):
        mark = err.problem_mark or err.context_mark
        where = f" at line {first_line + mark.line}, column {mark.column + 1}" if mark else ""
        return f"{err.problem or err.context or type(err).__name__}{where}"
    if isinstance(err, YAMLError):
        return type(err).__name__
    # The safe loader raises ValueError for a date it parses but cannot build, such as 2026-02-30.
    return f"a value it cannot build ({err})"


def frontmatter_name(skill_md):
    # Decode the bytes rather than read_text(), which turns a bare CR into a newline, so that only
    # the CR of a CRLF ending is allowed after a fence. Split on newlines only: splitlines() would
    # also split on characters YAML rejects, such as a vertical tab, and the join below would turn
    # them into newlines the parser accepts.
    # A CRLF checkout reads as LF, so YAML sees the same text either way; a bare CR is kept.
    lines = skill_md.read_bytes().decode("utf-8").replace("\r\n", "\n").split("\n")
    if not lines or not is_fence(lines[0]):
        raise SkillFolderError(f"{skill_md}: missing YAML frontmatter")
    end = next((i for i in range(1, len(lines)) if is_fence(lines[i])), None)
    if end is None:
        raise SkillFolderError(f"{skill_md}: missing YAML frontmatter closing delimiter")
    try:
        frontmatter = YAML(typ="safe", pure=True).load("\n".join(lines[1:end]))
    except (YAMLError, ValueError) as err:
        # The frontmatter starts on the file's second line.
        raise SkillFolderError(f"{skill_md}: invalid YAML frontmatter: {yaml_problem(err, 2)}") from err
    if not isinstance(frontmatter, dict):
        raise SkillFolderError(f"{skill_md}: YAML frontmatter must be a mapping")
    return frontmatter.get("name")


def version(skill_dir, files):
    """A hash of each file's path and git blob id.

    git hash-object applies the checkout's line-ending and clean filters, so a CRLF checkout on
    Windows gets the same blob ids as the LF checkout in CI.
    """
    out = subprocess.run(
        ["git", "hash-object", "--stdin-paths"],
        cwd=skill_dir,
        input="".join(f"{(skill_dir / path).resolve()}\n" for path in files),
        check=True,
        capture_output=True,
        encoding="utf-8",
    ).stdout.split()
    digest = hashlib.sha256()
    if len(out) != len(files):
        raise SkillFolderError(f"{skill_dir}: git hash-object returned {len(out)} ids for {len(files)} files")
    for path, blob in zip(files, out):
        digest.update(f"{path}\0{blob}\n".encode("utf-8"))
    return digest.hexdigest()[:16]


def build(skills_dir):
    skills = []
    errors = []
    for skill_dir in sorted(p for p in skills_dir.iterdir() if p.is_dir()):
        files = listed_files(skill_dir)
        if not files:
            continue
        name = skill_dir.name
        if "SKILL.md" not in files:
            errors.append(f"{skill_dir}: no SKILL.md, so OpenCode would skip it")
            continue
        try:
            declared = frontmatter_name(skill_dir / "SKILL.md")
        except SkillFolderError as err:
            errors.append(str(err))
            continue
        if declared != name:
            errors.append(
                f"{skill_dir}/SKILL.md: frontmatter name is {declared!r}, not the folder name {name!r}"
            )
            continue
        skills.append({"name": name, "files": files, "version": version(skill_dir, files)})
    if errors:
        raise SkillFolderError(*errors)
    if not skills:
        raise SkillFolderError(f"{skills_dir}: no skill folders")
    return json.dumps({"skills": skills}, indent=2) + "\n"


def current(index):
    """The parsed index, so a formatter's layout of the JSON does not count as a change."""
    try:
        return json.loads(index.read_text(encoding="utf-8"))
    except (FileNotFoundError, ValueError):
        return None


def write(index, text):
    """Writes a new file and renames it over the index, so a link put there is replaced, not followed."""
    tmp = index.with_name(f".{index.name}.tmp")
    fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_EXCL | getattr(os, "O_NOFOLLOW", 0), 0o644)
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
        os.replace(tmp, index)
    except BaseException:
        tmp.unlink(missing_ok=True)
        raise


def one_line(text):
    """Escapes control characters, so no message line can start a workflow command of its own."""
    return "".join(c if c.isprintable() else c.encode("unicode_escape").decode("ascii") for c in text)


def report(message):
    print(f"error: {one_line(message)}", file=sys.stderr)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="fail if an index is out of date")
    parser.add_argument("dirs", nargs="+", type=Path, metavar="DIR", help="a plugin's skills/ directory")
    args = parser.parse_args(argv)

    status = 0
    for skills_dir in args.dirs:
        if not skills_dir.is_dir():
            report(f"{skills_dir} is not a directory")
            status = 1
            continue
        index = skills_dir / INDEX
        if index.is_symlink():
            # Reading or writing through it would reach a file outside the skills folder.
            report(f"{index} is a symbolic link; replace it with a regular file")
            status = 1
            continue
        try:
            expected = build(skills_dir)
        except SkillFolderError as err:
            for message in err.args:
                report(message)
            status = 1
            continue
        if current(index) == json.loads(expected):
            continue
        if args.check:
            report(f"{index} is out of date")
            status = 1
        else:
            write(index, expected)
            print(f"wrote {one_line(str(index))}")
    return status


if __name__ == "__main__":
    sys.exit(main())
