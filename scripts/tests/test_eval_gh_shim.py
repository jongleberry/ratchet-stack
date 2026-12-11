"""Tests for evals/bin/gh, the shim scripts/run-evals.sh puts first on an eval agent's PATH."""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SHIM = Path(__file__).resolve().parents[2] / "evals" / "bin" / "gh"


class EvalGhShimTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.outside = Path(tmp.name)
        self.root = self.outside / "workspace"
        (self.root / ".git").mkdir(parents=True)

    def run_shim(self, cwd, *args):
        return subprocess.run([str(SHIM), *args], cwd=cwd, capture_output=True, text=True)

    def stand_in(self, directory, label):
        (directory / "bin").mkdir(exist_ok=True)
        stand_in = directory / "bin" / "gh"
        stand_in.write_text(f'#!/bin/sh\necho "{label}: $*"\n')
        stand_in.chmod(0o755)

    def test_runs_the_journal_harness_stand_in(self):
        (self.root / ".harness").mkdir()
        self.stand_in(self.root, "stand-in")
        result = self.run_shim(self.root, "issue", "list")
        self.assertEqual((result.returncode, result.stdout), (0, "stand-in: issue list\n"))

    def test_runs_a_case_s_own_stand_in(self):
        self.stand_in(self.root, "case stub")
        result = self.run_shim(self.root, "pr", "create", "--body-file", "body.md")
        self.assertEqual(result.stdout, "case stub: pr create --body-file body.md\n")

    def test_finds_the_stand_in_from_a_subdirectory(self):
        self.stand_in(self.root, "stand-in")
        (self.root / "src" / "deep").mkdir(parents=True)
        result = self.run_shim(self.root / "src" / "deep", "pr", "view", "1")
        self.assertEqual(result.stdout, "stand-in: pr view 1\n")

    def test_fails_without_a_stand_in(self):
        result = self.run_shim(self.root, "issue", "list")
        self.assertEqual(result.returncode, 4)
        self.assertIn("connected no gh stand-in", result.stderr)

    def test_never_runs_a_bin_gh_above_the_repository_root(self):
        self.stand_in(self.outside, "reached")
        result = self.run_shim(self.root, "auth", "status")
        self.assertEqual((result.returncode, result.stdout), (4, ""))

    def test_fails_outside_any_repository(self):
        result = self.run_shim("/", "auth", "status")
        self.assertEqual(result.returncode, 4)

    def test_is_executable(self):
        self.assertTrue(os.access(SHIM, os.X_OK))


if __name__ == "__main__":
    unittest.main()
