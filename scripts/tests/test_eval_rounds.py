"""Tests that scripts/eval-rounds.py keeps case names from the eval agent in every round."""

import contextlib
import importlib.util
import io
import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest import mock

SCRIPT = Path(__file__).resolve().parents[1] / "eval-rounds.py"
spec = importlib.util.spec_from_file_location("eval_rounds", SCRIPT)
eval_rounds = importlib.util.module_from_spec(spec)
spec.loader.exec_module(eval_rounds)

# Stands in for `claude`. Logs its arguments and the case folders it can see, and fails the first
# attempt of the first case in round 1, which leaves that case undecided.
CLAUDE = """#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
args = sys.argv[1:]
flag = lambda name: args[args.index(name) + 1] if name in args else None
plugin, only = Path(args[2]), flag("--case")
folders = sorted(p.parent for p in plugin.glob("evals/*/*/prompt.md"))
with open(os.environ["CLAUDE_LOG"], "a") as log:
    log.write(json.dumps({"plugin": args[2], "case": only, "folders": [str(f.relative_to(plugin)) for f in folders]}) + "\\n")
cases = []
for index, folder in enumerate(folders):
    if only in (None, folder.name):
        runs = [
            {"error": None, "graders": [{"name": "outcome", "passed": not (only is None and index == 0 and attempt == 0)}]}
            for attempt in range(int(flag("--runs")))
        ]
        cases.append({"name": folder.name, "dir": str(folder.relative_to(plugin)), "arms": {"with": runs}})
Path(flag("--json")).write_text(json.dumps({"costUsd": 0.5, "suite": {"root": str(plugin)}, "cases": cases}))
"""


class EvalRoundsTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        for case in ("limits/answers-429", "limits/key-by-network"):
            folder = self.root / "plugins/demo/evals" / case
            folder.mkdir(parents=True)
            (folder / "prompt.md").write_text("---\ntags: [limits]\n---\n\nprompt\n")
        (self.root / "evals/results").mkdir(parents=True)
        claude = self.root / "bin/claude"
        claude.parent.mkdir()
        claude.write_text(CLAUDE)
        claude.chmod(0o755)

    def test_a_later_round_selects_the_numbered_case(self):
        log = self.root / "log"
        environ = {"PATH": f"{self.root / 'bin'}{os.pathsep}{os.environ['PATH']}", "CLAUDE_LOG": str(log)}
        with (
            mock.patch.object(eval_rounds, "ROOT", self.root),
            mock.patch.dict(os.environ, environ),
            contextlib.redirect_stdout(io.StringIO()),
        ):
            self.assertEqual(eval_rounds.main(["--plugin", "plugins/demo"], {}), 0)

        first, second = [json.loads(line) for line in log.read_text().splitlines()]
        folders = ["evals/group-01/case-0001", "evals/group-01/case-0002"]
        for call in (first, second):
            self.assertEqual(call["folders"], folders)
            self.assertFalse(call["plugin"].startswith(str(self.root / "plugins")), call["plugin"])
        self.assertEqual((first["case"], second["case"]), (None, "case-0001"))

        merged = json.loads((self.root / "evals/results/latest-demo.json").read_text())
        attempts = {case["dir"]: [eval_rounds.attempt_passed(run) for run in case["arms"]["with"]] for case in merged["cases"]}
        self.assertEqual(
            attempts, {"evals/limits/answers-429": [False, True, True], "evals/limits/key-by-network": [True, True]}
        )


if __name__ == "__main__":
    unittest.main()
