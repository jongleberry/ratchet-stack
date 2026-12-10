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
import subprocess
import sys
from pathlib import Path

from ruamel.yaml import YAML, YAMLError

INDEX = "index.json"


class SkillFolderError(Exception):
    pass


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


def frontmatter_name(skill_md):
    # Split on newlines only: splitlines() would also split on characters YAML rejects, such as a
    # vertical tab, and the join below would turn them into newlines the parser accepts.
    lines = skill_md.read_text(encoding="utf-8").split("\n")
    if not lines or lines[0].rstrip() != "---":
        raise SkillFolderError(f"{skill_md}: missing YAML frontmatter")
    end = next((i for i in range(1, len(lines)) if lines[i].rstrip() == "---"), None)
    if end is None:
        raise SkillFolderError(f"{skill_md}: missing YAML frontmatter closing delimiter")
    try:
        frontmatter = YAML(typ="safe", pure=True).load("\n".join(lines[1:end]))
    except (YAMLError, ValueError) as err:
        # The safe loader raises ValueError for a date it parses but cannot build, such as 2026-02-30.
        raise SkillFolderError(f"{skill_md}: invalid YAML frontmatter: {err}") from err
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
        raise SkillFolderError("\n".join(errors))
    if not skills:
        raise SkillFolderError(f"{skills_dir}: no skill folders")
    return json.dumps({"skills": skills}, indent=2) + "\n"


def current(index):
    """The parsed index, so a formatter's layout of the JSON does not count as a change."""
    try:
        return json.loads(index.read_text(encoding="utf-8"))
    except (FileNotFoundError, ValueError):
        return None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="fail if an index is out of date")
    parser.add_argument("dirs", nargs="+", type=Path, metavar="DIR", help="a plugin's skills/ directory")
    args = parser.parse_args(argv)

    status = 0
    for skills_dir in args.dirs:
        if not skills_dir.is_dir():
            print(f"error: {skills_dir} is not a directory", file=sys.stderr)
            status = 1
            continue
        try:
            expected = build(skills_dir)
        except SkillFolderError as err:
            print(f"error: {err}", file=sys.stderr)
            status = 1
            continue
        index = skills_dir / INDEX
        if current(index) == json.loads(expected):
            continue
        if args.check:
            print(f"error: {index} is out of date", file=sys.stderr)
            status = 1
        else:
            index.write_text(expected, encoding="utf-8")
            print(f"wrote {index}")
    return status


if __name__ == "__main__":
    sys.exit(main())
