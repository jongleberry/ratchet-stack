"""Tests for two rules in scripts/check-evals.sh: only a plugin's eval suite is named evals, and a
skill's description opens with the instruction to load it and stays under 400 characters."""

import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
MESSAGE = "is a folder named evals inside a plugin"
OPENING = "You must load this before you answer or act when "
FIRED = "---\ntype: tool_used\ntool: Skill\ninput_match: '\"skill\"\\s*:\\s*\"(?:[\\w-]+:)?{name}\"'\n---\n"


class EvalsFolderNameTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        (self.root / "scripts").mkdir()
        shutil.copy(REPO / "scripts" / "check-evals.sh", self.root / "scripts")
        # The rest of the script's checks run too; stand-ins keep them quiet.
        for name in ("check-cases.py", "check-review-checks.py", "eval-docs.py"):
            (self.root / "scripts" / name).write_text("")
        (self.root / "evals").mkdir()
        # A skill with a skill-fired case listed in cases.csv passes every other check.
        self.cases = ["demo/fires"]
        self.add_skill("demo")
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)

    def add_skill(self, name):
        self.write(f"plugins/demo/skills/{name}/SKILL.md", f"---\nname: {name}\ndescription: {OPENING}testing.\n---\n")
        self.write(f"plugins/demo/evals/{name}/fires/prompt.md", "Do the task.\n")
        self.write(f"plugins/demo/evals/{name}/fires/graders/skill-fired.md", FIRED.format(name=name))

    def write(self, path, text):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text)

    def run_check(self):
        """The script's exit status and its folder-name errors."""
        (self.root / "evals" / "cases.csv").write_text("case\n" + "".join(f"{c}\n" for c in self.cases))
        subprocess.run(["git", "add", "-A"], cwd=self.root, check=True)
        result = subprocess.run(
            ["bash", "scripts/check-evals.sh"], cwd=self.root, capture_output=True, text=True, timeout=60
        )
        return result.returncode, [line for line in result.stderr.splitlines() if MESSAGE in line]

    def test_allows_the_plugin_eval_suite(self):
        self.assertEqual(self.run_check(), (0, []))

    def test_fails_a_skill_named_evals(self):
        # Its cases sit in plugins/demo/evals/evals, which the runner hides too.
        self.add_skill("evals")
        self.cases.append("evals/fires")
        hint = "the eval runner hides it from the agent. Rename it."
        self.assertEqual(
            self.run_check(),
            (
                1,
                [
                    f"::error::plugins/demo/evals/evals {MESSAGE}; {hint}",
                    f"::error::plugins/demo/skills/evals {MESSAGE}; {hint}",
                ],
            ),
        )

    def test_fails_a_folder_named_evals_inside_a_case(self):
        self.write("plugins/demo/evals/demo/fires/base/evals/x.json", "{}\n")
        status, errors = self.run_check()
        self.assertEqual(status, 1)
        self.assertEqual(len(errors), 1)
        self.assertIn("plugins/demo/evals/demo/fires/base/evals ", errors[0])

    def test_ignores_a_file_named_evals(self):
        self.write("plugins/demo/skills/demo/references/evals", "not a folder\n")
        self.assertEqual(self.run_check(), (0, []))

    def test_checks_the_description_opening_and_length(self):
        longest = OPENING + "x" * (399 - len(OPENING))
        for text, status in {
            longest: 0,
            f"'{longest}'": 0,
            f'"{longest}"': 0,
            longest + "x": 1,
            f"'{longest}x'": 1,
            "Use when testing.": 1,
        }.items():
            with self.subTest(text[:40], length=len(text)):
                self.write("plugins/demo/skills/demo/SKILL.md", f"---\nname: demo\ndescription: {text}\n---\n")
                self.assertEqual(self.run_check(), (status, []))

    def test_reads_the_description_from_one_frontmatter_line(self):
        good = f"description: {OPENING}testing.\n"
        for name, text, status in (
            ("wrapped", f"---\nname: demo\n{good}  and more\n---\n", 1),
            ("wrapped after a blank line", f"---\n{good}\n  and more\nname: demo\n---\n", 1),
            ("only in the body", f"---\nname: demo\n---\n{good}", 1),
            ("another key is nested", f"---\n{good}metadata:\n  type: x\n---\n\n  indented body\n", 0),
        ):
            with self.subTest(name):
                self.write("plugins/demo/skills/demo/SKILL.md", text)
                self.assertEqual(self.run_check(), (status, []))


if __name__ == "__main__":
    unittest.main()
