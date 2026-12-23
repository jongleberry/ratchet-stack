"""Tests for scripts/sync-case-instructions.py, and that this repository's cases are in sync."""

import contextlib
import importlib.util
import io
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "scripts" / "sync-case-instructions.py"
spec = importlib.util.spec_from_file_location("sync_case_instructions", SCRIPT)
sync = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sync)


class SyncCaseInstructionsTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.fixture = self.write("journal/one", "# harness/setup.sh\nprintf '# Notes\\n\\nBe kind.\\n' >AGENTS.md\n")
        self.prompt = self.fixture.parent / "prompt.md"

    def write(self, case, script):
        folder = self.root / "plugins/agent-journaling/evals" / case
        folder.mkdir(parents=True)
        (folder / "prompt.md").write_text("---\ntags: [journal]\n---\n\nDo it.\n")
        (folder / "fixture.sh").write_text(script)
        return folder / "fixture.sh"

    def run_main(self, *argv):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = sync.main(list(argv), self.root)
        return code, out.getvalue()

    def test_writes_the_fixture_s_instructions_and_then_has_nothing_to_do(self):
        self.assertEqual(self.run_main()[0], 0)
        self.assertEqual(
            self.prompt.read_text(),
            f"---\ntags: [journal]\n{sync.KEY}\n  {sync.INTRO}\n\n  # Notes\n\n  Be kind.\n---\n\nDo it.\n",
        )
        self.assertEqual(self.run_main("--check"), (0, ""))

    def test_check_names_a_stale_case_and_writes_nothing(self):
        before = self.prompt.read_text()
        code, out = self.run_main("--check")
        self.assertEqual(code, 1)
        self.assertIn("out of date", out)
        self.assertIn("journal/one/prompt.md", out)
        self.assertEqual(self.prompt.read_text(), before)

    def test_replaces_an_old_copy(self):
        self.run_main()
        self.fixture.write_text("# harness/setup.sh\necho New. >AGENTS.md\n")
        self.run_main()
        self.assertIn("  New.\n---\n", self.prompt.read_text())
        self.assertNotIn("Be kind.", self.prompt.read_text())

    def test_leaves_a_case_without_the_harness_alone(self):
        other = self.write("journal/two", "true\n").parent / "prompt.md"
        before = other.read_text()
        self.run_main()
        self.assertEqual(other.read_text(), before)

    def test_this_repository_s_cases_are_in_sync(self):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = sync.main(["--check"], ROOT)
        self.assertEqual(code, 0, f"run python3 scripts/sync-case-instructions.py\n{out.getvalue()}")


if __name__ == "__main__":
    unittest.main()
