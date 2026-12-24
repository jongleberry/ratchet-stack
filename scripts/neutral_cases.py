#!/usr/bin/env python3
"""Runs `claude plugin eval` on a copy of a plugin whose cases sit in numbered folders.

The runner lists a case's folder in the sandbox settings it shows the agent, and a name such as
`keys-share-one-hash-tag` states the answer. That raises the score of both arms, and can make a
case look like one the model passes unaided (#398). So the runner gets a temporary copy in which
`evals/<skill>/<case>` is `evals/group-01/case-0001`, and the results get the real names back.

Usage: scripts/neutral_cases.py plugins/<plugin> -- claude plugin eval plugins/<plugin> [flags]
A `--case <glob>` in the flags selects cases by their real names, and may be repeated. Exits as the
command does.
"""
import fnmatch
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

RESULTS = "results"


class Stage:
    """A temporary copy of a plugin with neutral case folders. Use it as a context manager."""

    def __init__(self, plugin, patterns=()):
        self.source = Path(plugin).resolve()
        self.patterns = patterns

    def __enter__(self):
        self._tmp = tempfile.TemporaryDirectory(prefix="plugin-")
        # Resolved, because the runner reports resolved paths and macOS links /var to /private/var.
        self.plugin = Path(self._tmp.name).resolve() / self.source.name
        try:
            self._copy()
        except BaseException:
            self._tmp.cleanup()
            raise
        return self

    def __exit__(self, *_):
        self._tmp.cleanup()

    def _selected(self, name):
        return not self.patterns or any(fnmatch.fnmatchcase(name, pattern) for pattern in self.patterns)

    def _copy(self):
        source, target = self.source / "evals", self.plugin / "evals"

        def skip(directory, names):
            """Leaves out the case folders, which are copied under new names, and old results."""
            path = Path(directory)
            if path == source:
                return [name for name in names if name == RESULTS]
            if path.parent == source:
                return [name for name in names if (path / name / "prompt.md").exists()]
            return []

        # Shared folders keep their place too: a fixture may name one through another skill's
        # folder, as `../../journal/harness/setup.sh` does.
        shutil.copytree(self.source, self.plugin, ignore=skip, symlinks=True)
        self.real = {}  # neutral case name -> (skill, case)
        self.neutral = {}  # (skill, case) -> neutral case name
        prompts = sorted(source.glob("*/*/prompt.md"))
        skills = sorted({prompt.parent.parent.name for prompt in prompts} - {RESULTS})
        self.groups = {skill: f"group-{number:02}" for number, skill in enumerate(skills, 1)}
        for number, prompt in enumerate(prompts, 1):
            case, skill = prompt.parent, prompt.parent.parent.name
            if skill == RESULTS or not self._selected(case.name):
                continue
            name = f"case-{number:04}"
            group = target / self.groups[skill]
            if not group.exists():
                shutil.copytree(target / skill, group, symlinks=True)
            shutil.copytree(case, group / name, symlinks=True)
            settings = group / name / "case.yaml"
            if settings.exists():
                settings.write_text(re.sub(r"(?m)^name:.*$", f"name: {name}", settings.read_text()))
            self.real[name] = (skill, case.name)
            self.neutral[(skill, case.name)] = name

    def restore(self, result):
        """Puts the real names and paths back into a parsed results file."""
        for case in result["cases"]:
            skill, name = self.real[Path(case["dir"]).name]
            case["dir"], case["name"] = f"evals/{skill}/{name}", name
        suite = result.get("suite") or {}
        if suite.get("root"):
            suite["root"] = str(self.source)
        for plugin in suite.get("plugins") or []:
            plugin["path"] = plugin["path"].replace(str(self.plugin), str(self.source))
        return result

    def restore_text(self, text):
        """Puts the real names back into a report."""
        text = text.replace(str(self.plugin), str(self.source))
        for skill, group in self.groups.items():
            text = text.replace(f"evals/{group}/", f"evals/{skill}/")
        return re.sub(r"\bcase-\d{4}\b", lambda m: self.real.get(m[0], ("", m[0]))[1], text)

    def keep_reports(self):
        """Copies the reports the runner wrote in the copy to the plugin's own results folder."""
        results = self.plugin / "evals" / RESULTS
        for path in sorted(p for p in results.rglob("*") if p.is_file()):
            target = self.source / "evals" / RESULTS / path.relative_to(results)
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(self.restore_text(path.read_text()))
            if path.suffix == ".html":
                print(f"Report kept: {target}")


def take_flag(command, flag):
    """The command without `flag`, and the values the flag had."""
    rest, values, words = [], [], iter(command)
    for word in words:
        if word == flag:
            values += [value for value in [next(words, None)] if value is not None]
        elif word.startswith(f"{flag}="):
            values.append(word.split("=", 1)[1])
        else:
            rest.append(word)
    return rest, values


def run(plugin, command):
    command, patterns = take_flag(command, "--case")
    _, outputs = take_flag(command, "--json")
    output = Path(outputs[-1]) if outputs else None
    with Stage(plugin, patterns) as stage:
        if not stage.real:
            print(f"No case of {plugin} matches --case {' '.join(patterns)}", file=sys.stderr)
            return 2
        if output:
            # An older run's file has real names already, so it must not reach restore() below.
            output.unlink(missing_ok=True)
        try:
            return subprocess.run([str(stage.plugin) if word == plugin else word for word in command]).returncode
        finally:
            # Also after Ctrl-C, since the copy is deleted next. Neither step may cost the other: a
            # report can fail to copy, and an interrupted runner can leave half a results file.
            try:
                if output and output.exists():
                    result = stage.restore(json.loads(output.read_text()))
                    output.write_text(json.dumps(result, indent=2) + "\n")
            finally:
                stage.keep_reports()


if __name__ == "__main__":
    if len(sys.argv) < 4 or sys.argv[2] != "--" or sys.argv[1] not in sys.argv[3:]:
        sys.exit(__doc__)
    sys.exit(run(sys.argv[1], sys.argv[3:]))
