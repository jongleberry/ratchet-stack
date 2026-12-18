"""Tests for the rule in scripts/check-evals.sh that only a plugin's eval suite is named evals."""

import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
MESSAGE = "is a folder named evals inside a plugin"


class EvalsFolderNameTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        (self.root / "scripts").mkdir()
        shutil.copy(REPO / "scripts" / "check-evals.sh", self.root / "scripts")
        # The rest of the script's checks run too; stand-ins keep them quiet.
        for name in ("check-cases.py", "eval-docs.py"):
            (self.root / "scripts" / name).write_text("")
        (self.root / "evals").mkdir()
        (self.root / "evals" / "cases.csv").write_text("case\n")
        self.write("plugins/demo/skills/demo/SKILL.md", "---\nname: demo\n---\n")
        self.write("plugins/demo/evals/demo/fires/prompt.md", "Do the demo.\n")
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)

    def write(self, path, text):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text)

    def run_check(self):
        subprocess.run(["git", "add", "-A"], cwd=self.root, check=True)
        result = subprocess.run(
            ["bash", "scripts/check-evals.sh"], cwd=self.root, capture_output=True, text=True, timeout=60
        )
        return [line for line in result.stderr.splitlines() if MESSAGE in line]

    def test_allows_the_plugin_eval_suite(self):
        self.assertEqual(self.run_check(), [])

    def test_fails_a_skill_named_evals(self):
        self.write("plugins/demo/skills/evals/SKILL.md", "---\nname: evals\n---\n")
        self.write("plugins/demo/skills/evals/references/a.md", "a\n")
        self.assertEqual(
            self.run_check(),
            [f"::error::plugins/demo/skills/evals {MESSAGE}; the eval runner hides it from the agent. Rename it."],
        )

    def test_fails_a_folder_named_evals_inside_a_case(self):
        self.write("plugins/demo/evals/demo/fires/base/evals/x.json", "{}\n")
        self.assertEqual(len(self.run_check()), 1)
        self.assertIn("plugins/demo/evals/demo/fires/base/evals ", self.run_check()[0])

    def test_ignores_a_file_named_evals(self):
        self.write("plugins/demo/skills/demo/references/evals", "not a folder\n")
        self.assertEqual(self.run_check(), [])


if __name__ == "__main__":
    unittest.main()
