"""Runs every eval case's fixture.sh. CI runs this on Linux and macOS, because an eval runs on either."""

import os
import subprocess
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIXTURES = sorted(ROOT.glob("plugins/*/evals/*/*/fixture.sh"))
# A git hook sets GIT_DIR, which would send a fixture's commits to the real repository.
ENV = {name: value for name, value in os.environ.items() if not name.startswith("GIT_")}


def failure(fixture):
    """What went wrong when this fixture ran in an empty directory, or None."""
    with tempfile.TemporaryDirectory() as workspace:
        # /bin/bash, not the first bash on PATH: on macOS it is 3.2, the oldest a fixture meets.
        run = subprocess.run(
            ["/bin/bash", str(fixture)], cwd=workspace, env=ENV, capture_output=True, text=True, timeout=60
        )
    if run.returncode:
        return f"{fixture.relative_to(ROOT)} exited {run.returncode}\n{run.stderr}"
    return None


class FixturesRunTest(unittest.TestCase):
    def test_every_fixture_runs(self):
        self.assertTrue(FIXTURES)
        with ThreadPoolExecutor(4) as pool:
            failures = [found for found in pool.map(failure, FIXTURES) if found]
        self.assertEqual(failures, [], "\n" + "\n".join(failures))


if __name__ == "__main__":
    unittest.main()
