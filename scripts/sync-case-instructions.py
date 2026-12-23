#!/usr/bin/env python3
"""Copies the AGENTS.md that each agent-journaling fixture writes into its case's prompt.md.

An eval run does not load AGENTS.md or CLAUDE.md, but a real session starts with them in context. So
each case whose fixture runs harness/setup.sh carries its AGENTS.md as `append_system_prompt`, the
last key of prompt.md's frontmatter. Run this after changing setup.sh or a fixture's AGENTS.md.

Usage: python3 scripts/sync-case-instructions.py [--check]
  --check  write nothing; name each case whose copy is out of date and exit 1
"""

import re
import subprocess
import sys
import tempfile
from pathlib import Path

INTRO = "Project instructions, from AGENTS.md in the working directory:"
KEY = "append_system_prompt: |"


def instructions(fixture):
    """The AGENTS.md this fixture writes."""
    with tempfile.TemporaryDirectory() as workspace:
        subprocess.run(["bash", str(fixture)], cwd=workspace, check=True, capture_output=True)
        return (Path(workspace) / "AGENTS.md").read_text(encoding="utf-8").rstrip()


def with_instructions(prompt, text):
    """prompt.md with its append_system_prompt block set to this text."""
    head, body = re.fullmatch(r"---\n(.*?)\n---\n(.*)", prompt, re.S).groups()
    head = head.split(f"\n{KEY}\n")[0]
    block = "\n".join(f"  {line}" if line else "" for line in [INTRO, "", *text.split("\n")])
    return f"---\n{head}\n{KEY}\n{block}\n---\n{body}"


def main(argv, root="."):
    stale = []
    for fixture in sorted(Path(root).glob("plugins/agent-journaling/evals/*/*/fixture.sh")):
        if "harness/setup.sh" not in fixture.read_text(encoding="utf-8"):
            continue
        path = fixture.parent / "prompt.md"
        prompt = path.read_text(encoding="utf-8")
        wanted = with_instructions(prompt, instructions(fixture.resolve()))
        if prompt == wanted:
            continue
        stale.append(path)
        if "--check" not in argv:
            path.write_text(wanted, encoding="utf-8")
    for path in stale:
        print(f"{'out of date' if '--check' in argv else 'updated'}: {path}")
    return 1 if stale and "--check" in argv else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
