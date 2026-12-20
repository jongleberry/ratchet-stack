"""Tests for scripts/check-review-checks.py."""

import contextlib
import importlib.util
import io
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "check-review-checks.py"
spec = importlib.util.spec_from_file_location("check_review_checks", SCRIPT)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)

PATH = "plugins/p/skills/s/review-checks/a-check.md"


def doc(when="The change adds a lock.", body="Claim to test: it holds.", name="a-check", extra=""):
    return f"---\nname: {name}\nwhen: {when}\n{extra}---\n\n{body}\n"


class ValueProblemTest(unittest.TestCase):
    def test_plain_value_passes(self):
        self.assertIsNone(mod.value_problem("The change adds a lock, or a retry."))

    def test_colon_space_in_plain_value_fails(self):
        self.assertIn("': '", mod.value_problem("noqa, type: ignore, or a rule"))

    def test_trailing_colon_fails(self):
        self.assertIn("': '", mod.value_problem("The change adds:"))

    def test_space_hash_fails(self):
        self.assertIn("comment", mod.value_problem("a lock #1"))

    def test_leading_indicator_fails(self):
        self.assertIn("quote it", mod.value_problem("- a list"))

    def test_empty_fails(self):
        self.assertEqual(mod.value_problem(""), "is empty")

    def test_single_quoted_passes_with_doubled_quote(self):
        self.assertIsNone(mod.value_problem("'a linter''s config: type: ignore'"))

    def test_single_quoted_unclosed_fails(self):
        self.assertIn("single-quoted", mod.value_problem("'open"))

    def test_double_quoted_passes_with_escape(self):
        self.assertIsNone(mod.value_problem('"a \\"quoted\\" word: ok"'))

    def test_quoted_empty_or_blank_fails(self):
        for value in ('""', "''", '"  "', "' '"):
            self.assertEqual(mod.value_problem(value), "is empty", value)

    def test_double_quoted_invalid_escape_fails(self):
        self.assertIn("escape", mod.value_problem('"a \\q b"'))

    def test_double_quoted_allowed_escapes_pass(self):
        self.assertIsNone(mod.value_problem('"tab\\t, unicode \\u00e9, slash \\/"'))

    def test_plain_null_boolean_or_number_fails(self):
        for value in ("null", "~", "true", "FALSE", "12", "-3.5e2", ".inf", ".nan", "0x1F"):
            self.assertIn("not a string", mod.value_problem(value), value)

    def test_plain_word_starting_like_a_keyword_passes(self):
        self.assertIsNone(mod.value_problem("nullable columns change"))

    def test_double_quoted_unclosed_fails(self):
        self.assertIn("double-quoted", mod.value_problem('"open'))


class ProblemsTest(unittest.TestCase):
    def test_valid_file_has_none(self):
        self.assertEqual(mod.problems(PATH, doc()), [])

    def test_quoted_name_is_read(self):
        self.assertEqual(mod.problems(PATH, doc(name="'a-check'")), [])

    def test_no_frontmatter(self):
        self.assertIn("frontmatter", mod.problems(PATH, "Claim to test: x.\n")[0])

    def test_multiline_frontmatter_value(self):
        text = "---\nname: a-check\nwhen: >\n  folded\n---\n\nBody.\n"
        self.assertTrue(any("one line" in p for p in mod.problems(PATH, text)))

    def test_unknown_key(self):
        self.assertTrue(any("unknown" in p for p in mod.problems(PATH, doc(extra="tags: x\n"))))

    def test_duplicate_key(self):
        self.assertTrue(any("twice" in p for p in mod.problems(PATH, doc(extra="when: again\n"))))

    def test_missing_when(self):
        text = "---\nname: a-check\n---\n\nBody.\n"
        self.assertIn("frontmatter has no when", mod.problems(PATH, text))

    def test_bad_when(self):
        self.assertTrue(any(p.startswith("when has") for p in mod.problems(PATH, doc(when="a: b"))))

    def test_name_with_unmatched_quote_fails(self):
        self.assertTrue(any("must match" in p for p in mod.problems(PATH, doc(name="'a-check"))))

    def test_bad_name(self):
        self.assertTrue(any("must match" in p for p in mod.problems(PATH, doc(name="A_check"))))

    def test_name_differs_from_file(self):
        self.assertTrue(any("differs" in p for p in mod.problems(PATH, doc(name="other"))))

    def test_empty_body(self):
        self.assertIn("body is empty", mod.problems(PATH, doc(body="")))

    def test_two_paragraphs(self):
        self.assertIn("body must be one paragraph", mod.problems(PATH, doc(body="One.\n\nTwo.")))

    def test_long_body_counts_code_points(self):
        self.assertEqual(mod.problems(PATH, doc(body="é" * 500)), [])
        self.assertTrue(any("501 characters" in p for p in mod.problems(PATH, doc(body="😀" * 501))))


class CheckTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        subprocess.run(["git", "init", "--quiet"], cwd=self.root, check=True)

    def add(self, path, text):
        file = self.root / path
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(text)
        subprocess.run(["git", "add", path], cwd=self.root, check=True)

    def test_reports_tracked_files_only(self):
        self.add(PATH, doc(when="type: ignore"))
        untracked = self.root / "plugins/p/skills/s/review-checks/b.md"
        untracked.write_text("not frontmatter")
        errors = mod.check(self.root)
        self.assertEqual(len(errors), 1)
        self.assertTrue(errors[0].startswith(PATH))

    def test_main_exit_codes(self):
        self.add(PATH, doc())
        self.assertEqual(mod.main(["x", str(self.root)]), 0)
        self.add(PATH, doc(body=""))
        with contextlib.redirect_stderr(io.StringIO()) as err:
            self.assertEqual(mod.main(["x", str(self.root)]), 1)
        self.assertIn("::error::", err.getvalue())


if __name__ == "__main__":
    unittest.main()
