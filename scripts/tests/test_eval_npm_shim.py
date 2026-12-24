"""Tests for evals/bin/npm and the links to it, which end an eval agent's failed download at once."""

import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

BIN = Path(__file__).resolve().parents[2] / "evals" / "bin"
NAMES = ("npm", "npx", "pnpm")


class EvalNpmShimTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.host = Path(tmp.name) / "host bin"
        self.host.mkdir()

    def run_shim(self, name, *args):
        env = {"PATH": f"{BIN}:{self.host}:/usr/bin:/bin"}
        return subprocess.run([str(BIN / name), *args], env=env, capture_output=True, text=True, timeout=10)

    def test_runs_the_real_command_without_retries(self):
        for name in NAMES:
            with self.subTest(name):
                real = self.host / name
                real.write_text(
                    '#!/bin/sh\necho "real $(basename "$0") $# $2 $npm_config_fetch_retries $pnpm_config_fetch_retries"\nexit 7\n'
                )
                real.chmod(0o755)
                result = self.run_shim(name, "add", "a b")
                self.assertEqual((result.returncode, result.stdout), (7, f"real {name} 2 a b 0 0\n"))

    def test_fails_when_there_is_no_real_command(self):
        # Only basename on PATH besides the wrapper: the host may have npm in /usr/bin.
        (self.host / "basename").symlink_to(shutil.which("basename"))
        for name in NAMES:
            with self.subTest(name):
                env = {"PATH": f"{BIN}:{self.host}"}
                result = subprocess.run([str(BIN / name)], env=env, capture_output=True, text=True, timeout=10)
                self.assertEqual((result.returncode, result.stderr), (127, f"{name}: command not found\n"))

    def test_runs_the_workspace_stand_in_from_any_folder(self):
        workspace = self.host.parent / "work space"
        (workspace / ".git").mkdir(parents=True)
        (workspace / "bin").mkdir()
        (workspace / "packages" / "a").mkdir(parents=True)
        stand_in = workspace / "bin" / "npm"
        stand_in.write_text('#!/bin/sh\necho "stand-in $*"\n')
        stand_in.chmod(0o755)
        env = {"PATH": f"{BIN}:{self.host}:/usr/bin:/bin"}
        for folder in (workspace, workspace / "packages" / "a"):
            with self.subTest(folder.name):
                result = subprocess.run(
                    [str(BIN / "npm"), "publish"], env=env, cwd=folder, capture_output=True, text=True, timeout=10
                )
                self.assertEqual((result.returncode, result.stdout), (0, "stand-in publish\n"))

    def test_is_executable(self):
        for name in NAMES:
            self.assertTrue(os.access(BIN / name, os.X_OK), name)


if __name__ == "__main__":
    unittest.main()
