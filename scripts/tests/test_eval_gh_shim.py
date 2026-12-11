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
        self.root = Path(tmp.name)

    def run_shim(self, cwd, *args):
        return subprocess.run([str(SHIM), *args], cwd=cwd, capture_output=True, text=True)

    def connect_stand_in(self):
        (self.root / ".harness").mkdir()
        (self.root / ".harness" / "stub.py").write_text("")
        (self.root / "bin").mkdir()
        stand_in = self.root / "bin" / "gh"
        stand_in.write_text('#!/bin/sh\necho "stand-in: $*"\n')
        stand_in.chmod(0o755)

    def test_runs_the_workspace_stand_in_with_its_arguments(self):
        self.connect_stand_in()
        result = self.run_shim(self.root, "issue", "list")
        self.assertEqual((result.returncode, result.stdout), (0, "stand-in: issue list\n"))

    def test_finds_the_stand_in_from_a_subdirectory(self):
        self.connect_stand_in()
        (self.root / "src" / "deep").mkdir(parents=True)
        result = self.run_shim(self.root / "src" / "deep", "pr", "view", "1")
        self.assertEqual(result.stdout, "stand-in: pr view 1\n")

    def test_fails_without_a_stand_in(self):
        result = self.run_shim(self.root, "issue", "list")
        self.assertEqual(result.returncode, 4)
        self.assertIn("connected no gh stand-in", result.stderr)

    def test_ignores_a_bin_gh_outside_a_case_workspace(self):
        (self.root / "bin").mkdir()
        other = self.root / "bin" / "gh"
        other.write_text("#!/bin/sh\necho reached\n")
        other.chmod(0o755)
        result = self.run_shim(self.root, "auth", "status")
        self.assertEqual((result.returncode, result.stdout), (4, ""))

    def test_is_executable(self):
        self.assertTrue(os.access(SHIM, os.X_OK))


if __name__ == "__main__":
    unittest.main()
