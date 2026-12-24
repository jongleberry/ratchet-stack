"""Tests for scripts/neutral_cases.py, which hides a case's telling folder name from the eval agent."""

import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

SCRIPTS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SCRIPTS))
from neutral_cases import Stage, run, take_flag  # noqa: E402  # importable only after the sys.path insert above

# Stands in for `claude plugin eval <plugin> ... --json <path>`: lists what it was given, and
# writes a results file and a report, naming cases and paths as the runner does.
RUNNER = """
import json, sys
from pathlib import Path
plugin, output = Path(sys.argv[1]), sys.argv[sys.argv.index("--json") + 1]
cases = sorted(p.parent for p in plugin.glob("evals/*/*/prompt.md"))
Path(sys.argv[2]).write_text(json.dumps([str(p.relative_to(plugin)) for p in sorted(plugin.rglob("*"))]))
Path(output).write_text(json.dumps({
    "suite": {"root": str(plugin), "plugins": [{"name": "demo", "path": str(plugin)}]},
    "cases": [{"name": c.name, "dir": str(c.relative_to(plugin))} for c in cases],
}))
report = plugin / "evals/results/run-1/report.html"
report.parent.mkdir(parents=True)
report.write_text(" ".join(str(c) for c in cases))
sys.exit(1)
"""


class NeutralCasesTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.plugin = self.root / "demo"
        self.write("skills/limits/SKILL.md", "rule")
        self.write("evals/limits/key-by-network/prompt.md", "prompt one")
        self.write("evals/limits/key-by-network/case.yaml", "name: key-by-network\ncontext:\n  name: kept\n")
        self.write("evals/limits/key-by-network/fixture.sh", 'cat "$(dirname "$0")/../workspace/seed"\n')
        self.write("evals/limits/answers-429/prompt.md", "prompt two")
        self.write("evals/limits/workspace/seed", "seeded")
        self.write("evals/queues/key-by-network/prompt.md", "prompt three")
        self.write("evals/results/old/report.html", "old")

    def write(self, path, text):
        target = self.plugin / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text)

    def run_script(self, *flags):
        (self.root / "runner.py").write_text(RUNNER)
        output, listing = self.root / "out.json", self.root / "listing.json"
        done = subprocess.run(
            [sys.executable, str(SCRIPTS / "neutral_cases.py"), str(self.plugin), "--",
             sys.executable, str(self.root / "runner.py"), str(self.plugin), str(listing), "--json", str(output), *flags],
            capture_output=True, text=True,
        )  # fmt: skip
        read = lambda path: json.loads(path.read_text()) if path.exists() else None
        return done, read(output), read(listing)

    def test_the_runner_sees_no_case_name(self):
        done, _, listing = self.run_script()
        self.assertEqual(done.returncode, 1, done.stderr)
        self.assertTrue(any(path.endswith("prompt.md") for path in listing))
        for name in ("key-by-network", "answers-429", "old"):
            self.assertFalse([path for path in listing if name in path], name)

    def test_results_and_reports_get_the_real_names(self):
        _, result, _ = self.run_script()
        self.assertEqual(
            sorted((case["dir"], case["name"]) for case in result["cases"]),
            [
                ("evals/limits/answers-429", "answers-429"),
                ("evals/limits/key-by-network", "key-by-network"),
                ("evals/queues/key-by-network", "key-by-network"),
            ],
        )
        self.assertEqual(result["suite"]["root"], str(self.plugin))
        self.assertEqual(result["suite"]["plugins"][0]["path"], str(self.plugin))
        report = (self.plugin / "evals/results/run-1/report.html").read_text()
        self.assertIn(str(self.plugin / "evals/queues/key-by-network"), report)
        self.assertNotIn("case-0", report)

    def test_case_flag_selects_by_real_name(self):
        for flags in (["--case", "answers-*"], ["--case=answers-*"]):
            _, result, _ = self.run_script(*flags)
            self.assertEqual([case["name"] for case in result["cases"]], ["answers-429"])

    def test_case_flag_may_be_repeated(self):
        self.write("evals/queues/own-queue/prompt.md", "prompt four")
        _, result, _ = self.run_script("--case", "answers-*", "--case=own-queue")
        self.assertEqual([case["name"] for case in result["cases"]], ["answers-429", "own-queue"])

    def test_an_interrupted_run_keeps_its_results(self):
        (self.root / "runner.py").write_text(RUNNER)
        output = self.root / "out.json"
        output.write_text('{"cases": [{"dir": "evals/limits/answers-429", "name": "answers-429"}]}')
        command = [sys.executable, str(self.root / "runner.py"), str(self.plugin), str(self.root / "list"), "--json", str(output)]
        real_run = subprocess.run
        for write in (True, False):  # interrupted after the runner wrote its files, and before

            def interrupted(words):
                if write:
                    real_run(words)
                raise KeyboardInterrupt

            with mock.patch("neutral_cases.subprocess.run", interrupted), self.assertRaises(KeyboardInterrupt):
                run(str(self.plugin), command)
            self.assertEqual(output.exists(), write)
            if write:
                names = {case["name"] for case in json.loads(output.read_text())["cases"]}
                self.assertEqual(names, {"answers-429", "key-by-network"})
                report = self.plugin / "evals/results/run-1/report.html"
                self.assertIn("evals/limits/answers-429", report.read_text())

    def test_a_report_that_cannot_be_copied_leaves_the_results_whole(self):
        (self.plugin / "evals/results/run-1/report.html").mkdir(parents=True)  # a folder in the report's place
        done, result, _ = self.run_script()
        self.assertIn("IsADirectoryError", done.stderr)
        self.assertEqual({case["name"] for case in result["cases"]}, {"answers-429", "key-by-network"})

    def test_a_damaged_results_file_leaves_the_reports(self):
        def damaged(_):
            (self.root / "out.json").write_text('{"cases": [')
            report = next(self.root.glob("copy/demo")) / "evals/results/run-1/report.html"
            report.parent.mkdir(parents=True)
            report.write_text("report")

        (self.root / "copy").mkdir()
        fixed = mock.Mock(cleanup=mock.Mock())
        fixed.name = str(self.root / "copy")
        with (
            mock.patch("neutral_cases.tempfile.TemporaryDirectory", return_value=fixed),
            mock.patch("neutral_cases.subprocess.run", damaged),
            self.assertRaises(json.JSONDecodeError),
        ):
            run(str(self.plugin), ["runner", str(self.plugin), "--json", str(self.root / "out.json")])
        self.assertEqual((self.plugin / "evals/results/run-1/report.html").read_text(), "report")

    def test_a_pattern_that_matches_nothing_runs_nothing(self):
        done, result, _ = self.run_script("--case", "nope")
        self.assertEqual((done.returncode, result), (2, None))
        self.assertIn("--case nope", done.stderr)

    def test_fixtures_still_reach_shared_folders(self):
        with Stage(self.plugin) as stage:
            case = stage.plugin / "evals" / stage.groups["limits"] / stage.neutral[("limits", "key-by-network")]
            done = subprocess.run(["bash", str(case / "fixture.sh")], capture_output=True, text=True)
            self.assertEqual(done.stdout, "seeded")
            self.assertTrue((stage.plugin / "evals/limits/workspace/seed").exists())
            self.assertEqual((case / "case.yaml").read_text(), f"name: {case.name}\ncontext:\n  name: kept\n")
        self.assertFalse(stage.plugin.exists())

    def test_take_flag_keeps_the_rest(self):
        self.assertEqual(take_flag(["a", "--case", "x", "b"], "--case"), (["a", "b"], ["x"]))
        self.assertEqual(take_flag(["a", "b"], "--case"), (["a", "b"], []))
        self.assertEqual(take_flag(["--case=x", "--case", "y"], "--case"), ([], ["x", "y"]))


if __name__ == "__main__":
    unittest.main()
