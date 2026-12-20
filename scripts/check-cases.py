"""Checks the eval cases' metadata that check-evals.sh leaves to Python. Prints one ::error:: line
per problem and exits 1 when there is any.

- An unquoted frontmatter value with ": " or " #" in it is invalid YAML or loses its tail, and so
  does a single-quoted value that a lone apostrophe ends early: the eval runner rejects the case.
- A case's case.yaml names its fixture script; the script must be tracked.
- An agent-journaling case that connects a service over MCP lists its stand-in plugin in
  `plugins:`, with the plugin under test; one that connects nothing over MCP lists none.
  Otherwise the agent sees tools the fixture never set up, or none of the tools it did.

Only files git tracks count, so an untracked draft cannot change the result.
Usage: python3 scripts/check-cases.py [root]
"""

import re
import subprocess
import sys
from pathlib import Path

SERVICES = ("agent-learnings", "agent-blackboard")
SETUP_WORDS = {"--cli", "--no-session", "gh", *SERVICES}
STAND_IN = re.compile(r"\.\./\.\./\.\./harness/plugins/([a-z-]+)")


class CheckError(Exception):
    """A file this check cannot read the way it needs to."""


def tracked(root, *patterns):
    """The tracked files matching these glob pathspecs, relative to root. Fails when root is not
    a git checkout, so the check never passes on an empty list by mistake."""
    specs = [f":(glob){p}" for p in patterns]
    result = subprocess.run(
        ["git", "-C", str(root), "ls-files", "-z", "--", *specs], capture_output=True, text=True
    )
    if result.returncode != 0:
        raise CheckError(f"git ls-files failed in {root}: {' '.join(result.stderr.split())}")
    return sorted(p for p in result.stdout.split("\0") if p)


def frontmatter(text):
    """The frontmatter's lines, or None when the file has none. Either fence may end in spaces or
    tabs, as YAML front matter parsers accept."""
    match = re.match(r"---[ \t]*\n(.*?)\n---[ \t]*(?:\n|$)", text, re.S)
    return match[1].split("\n") if match else None


def strip_comment(text):
    """The text before a YAML or shell comment: a # at the start or after whitespace."""
    return re.sub(r"(?:^|\s)#.*$", "", text).strip()


def scalar(item):
    """One list entry as a string, or a CheckError for anything that is not a plain string."""
    item = item.strip()
    if not item or item[0] in "[{&*!|>":
        raise CheckError(f"a plugins entry is not a string: {item!r}")
    if item[0] in "'\"":
        if len(item) < 2 or item[-1] != item[0]:
            raise CheckError(f"a plugins entry has an unclosed quote: {item!r}")
        return item[1:-1]
    return item


def listed_plugins(text):
    """The entries of the frontmatter's `plugins:` key, as a flow list or a block list. Text
    outside the frontmatter does not count. Raises CheckError for a list it cannot read."""
    lines = frontmatter(text) or []
    for i, line in enumerate(lines):
        key = re.match(r"(?:plugins|'plugins'|\"plugins\")\s*:\s*(.*)$", line)
        if not key:
            continue
        value = strip_comment(key[1])
        j = i
        if not value and j + 1 < len(lines) and lines[j + 1].strip().startswith("["):
            j += 1
            value = strip_comment(lines[j])
        if value.startswith("["):
            while "]" not in value:
                j += 1
                if j >= len(lines):
                    raise CheckError("the plugins list has no closing ]")
                value += " " + strip_comment(lines[j])
            if re.search(r"[\[{]", value[1 : value.index("]")]):
                raise CheckError(f"a plugins entry is not a string: {value!r}")
            if value.rstrip() != value[: value.index("]") + 1]:
                raise CheckError("the plugins list has text after its closing ]")
            items = [item for item in value[1 : value.index("]")].split(",") if item.strip()]
        elif value:
            raise CheckError(f"plugins is not a list: {value!r}")
        else:
            items = []
            for item in lines[i + 1 :]:
                # A blank or comment-only line inside the list does not end it.
                if not item.strip() or item.strip().startswith("#"):
                    continue
                entry = re.match(r"\s*-\s+(.*)$", item)
                if not entry:
                    break
                items.append(strip_comment(entry[1]))
        return [scalar(item) for item in items]
    return []


def scaffold_script(case_yaml):
    """The fixture script a case.yaml names under context.scaffold_script, or None when it names
    none. Raises CheckError when scaffold_script appears in a form this check cannot read, such
    as a flow mapping, so a configured fixture is never skipped."""
    in_context = False
    for line in case_yaml.split("\n"):
        if re.match(r"context\s*:\s*(?:#.*)?$", line):
            in_context = True
            continue
        if in_context and line and not line[0].isspace():
            in_context = False
        name = re.match(r"\s+scaffold_script\s*:\s*(.*)$", line) if in_context else None
        if name:
            value = strip_comment(name[1])
            return value[1:-1] if value[:1] in "'\"" and value[-1:] == value[:1] else value
    if "scaffold_script" in case_yaml:
        raise CheckError("could not read context.scaffold_script in case.yaml")
    return None


def setup_words(fixture):
    """The arguments of the fixture's one setup.sh call. Raises CheckError when the call is
    missing, repeated, or has an argument this check cannot read, such as a variable."""
    # A comment line is not a call, and a comment after the call is not one of its arguments.
    calls = [strip_comment(line) for line in fixture.split("\n") if "setup.sh" in strip_comment(line)]
    if len(calls) != 1:
        raise CheckError(f"expected one setup.sh call, found {len(calls)}")
    call = re.fullmatch(r'\s*bash "\$here/[^"]*harness/setup\.sh"((?: +[a-z-]+)*)\s*', calls[0])
    if call is None:
        raise CheckError(f"could not read the services in the setup.sh call: {calls[0].strip()}")
    words = call[1].split()
    unknown = sorted(set(words) - SETUP_WORDS)
    if unknown:
        raise CheckError(f"the setup.sh call has unknown arguments {unknown}")
    return words


def quote_problem(lines):
    """True when a frontmatter value is a plain value with ': ' or ' #' in it, on its first line
    or a continuation line, or a single-quoted value that a lone apostrophe ends early."""
    plain = False
    for line in lines:
        if re.match(r"[ \t]*#", line):
            continue
        key = re.match(r"[A-Za-z_][\w-]*:[ \t]*(.*)$", line)
        if key:
            value = key[1]
            plain = value != "" and value[0] not in "\"'[{|>#"
            if plain and re.search(r": | #", value):
                return True
            if value.startswith("'") and single_quoted_tail(value) is False:
                return True
            continue
        if line[:1] in " \t" and plain and re.search(r": | #", line):
            return True
    return False


def single_quoted_tail(value):
    """For a value starting with ', whether what follows its closing quote is only a comment.
    None when the quote does not close on this line, as in a value that wraps."""
    i = 1
    while i < len(value):
        if value[i] == "'":
            if value[i + 1 : i + 2] == "'":
                i += 2
                continue
            rest = value[i + 1 :]
            return rest.strip() == "" or re.match(r"[ \t]+#", rest) is not None
        i += 1
    return None


def check(root):
    """Every problem in the tracked files under root, as messages."""
    root = Path(root)
    errors = []
    prompts = tracked(root, "plugins/*/evals/*/*/prompt.md")
    if not prompts:
        raise CheckError(f"no tracked eval cases under {root}/plugins/*/evals")
    for path in tracked(root, "plugins/*/skills/*/SKILL.md") + prompts:
        lines = frontmatter((root / path).read_text(encoding="utf-8"))
        if lines is None:
            errors.append(f"{path} has no frontmatter: a --- line at the top and a closing --- line")
        elif quote_problem(lines):
            errors.append(
                f"{path} has an unquoted frontmatter value containing ': ' or ' #', or a "
                "single-quoted one with a lone '; quote it, or double the '"
            )
    files = set(tracked(root, "plugins/*/evals/*/*/**"))
    for case_yaml in sorted(f for f in files if re.fullmatch(r"plugins/[^/]+/evals/[^/]+/[^/]+/case\.yaml", f)):
        case = case_yaml.rsplit("/", 1)[0]
        try:
            script = scaffold_script((root / case_yaml).read_text(encoding="utf-8"))
        except CheckError as err:
            errors.append(f"{case}: {err}")
            continue
        if script is None:
            continue
        if f"{case}/{script}" not in files:
            errors.append(f"{case}: case.yaml names the fixture {script}, which git does not track")
            continue
        if not case.startswith("plugins/agent-journaling/"):
            continue
        try:
            words = setup_words((root / case / script).read_text(encoding="utf-8"))
            plugins = listed_plugins((root / case / "prompt.md").read_text(encoding="utf-8"))
        except CheckError as err:
            errors.append(f"{case}: {err}")
            continue
        mcp = set() if "--cli" in words else {w for w in words if w in SERVICES}
        listed = {m[1] for p in plugins if (m := STAND_IN.fullmatch(p))}
        if mcp != listed:
            errors.append(f"{case}: the fixture connects {sorted(mcp)} over MCP but prompt.md lists {sorted(listed)}")
        if mcp and "../../.." not in plugins:
            errors.append(f"{case}: plugins: must list the plugin under test, '../../..'")
    return errors


def main(argv):
    root = argv[1] if len(argv) > 1 else "."
    try:
        errors = check(root)
    except CheckError as err:
        errors = [str(err)]
    for error in errors:
        print(f"::error::{error}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
