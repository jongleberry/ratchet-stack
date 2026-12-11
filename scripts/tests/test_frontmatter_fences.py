"""Every script that reads a prompt.md's frontmatter finds the same block, whatever whitespace ends
its fences, so evals:check and the scripts that score a case never disagree on its priority."""

import importlib.util
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parents[1]


def load(name):
    spec = importlib.util.spec_from_file_location(name.replace("-", "_"), SCRIPTS / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


check_cases = load("check-cases")
eval_docs = load("eval-docs")
eval_rounds = load("eval-rounds")

PROMPTS = {
    "plain fences": "---\ntags: [journal, priority-critical]\n---\n\nDo the task.\n",
    "fences ending in spaces or tabs": "--- \t\ntags: [journal, priority-critical]\n---  \n\nDo it.\n",
    "a closing fence at the end of the file": "---\ntags: [journal, priority-critical]\n---",
}


class FrontmatterFencesTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.prompt = Path(tmp.name) / "prompt.md"
        original = eval_docs.case_dir
        eval_docs.case_dir = lambda case: Path(tmp.name)
        self.addCleanup(setattr, eval_docs, "case_dir", original)

    def check_evals_tags(self):
        """The tags check-evals.sh reads, with the same awk program it runs."""
        script = (SCRIPTS / "check-evals.sh").read_text()
        program = script.split("tags=\"$(awk '", 1)[1].split("'", 1)[0]
        return subprocess.run(["awk", program, str(self.prompt)], capture_output=True, text=True, check=True).stdout

    def test_every_reader_finds_the_priority(self):
        for name, text in PROMPTS.items():
            with self.subTest(name):
                self.prompt.write_text(text)
                self.assertIsNotNone(check_cases.frontmatter(text))
                self.assertIn("priority-critical", self.check_evals_tags())
                self.assertEqual(eval_docs.priority("journal/case"), "critical")
                self.assertEqual(eval_rounds.priority(text), "critical")

    def test_no_reader_finds_a_block_without_a_closing_fence(self):
        text = "---\ntags: [journal, priority-critical]\n\nDo the task.\n"
        self.prompt.write_text(text)
        self.assertIsNone(check_cases.frontmatter(text))
        self.assertEqual(eval_docs.priority("journal/case"), "medium")
        self.assertEqual(eval_rounds.priority(text), "medium")


if __name__ == "__main__":
    unittest.main()
