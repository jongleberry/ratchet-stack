import contextlib
import io
import json
import subprocess
import tempfile
import unittest
from pathlib import Path

import skills_index


def skill_md(name):
    return f"---\nname: {name}\ndescription: Use when testing.\n---\n\nBody.\n"


class SkillsIndexTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        (self.root / ".gitignore").write_text("__pycache__/\n")
        self.skills = self.root / "skills"
        self.write("alpha/SKILL.md", skill_md("alpha"))
        self.write("alpha/references/b.md", "b\n")
        self.write("beta/SKILL.md", skill_md("beta"))

    def write(self, path, text):
        target = self.skills / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text)

    def write_bytes(self, path, data):
        """Writes exactly these bytes: write_text() would translate line endings on some platforms."""
        target = self.skills / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)

    def run_main(self, *args):
        err = io.StringIO()
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(err):
            status = skills_index.main([*args, str(self.skills)])
        return status, err.getvalue()

    def index(self):
        return json.loads((self.skills / "index.json").read_text())

    def test_lists_every_file_and_skips_ignored_ones(self):
        self.write("alpha/scripts/__pycache__/x.pyc", "cache")
        self.assertEqual(self.run_main(), (0, ""))
        self.assertEqual(
            [(s["name"], s["files"]) for s in self.index()["skills"]],
            [("alpha", ["SKILL.md", "references/b.md"]), ("beta", ["SKILL.md"])],
        )

    def test_check_passes_when_current_and_ignores_formatting(self):
        self.run_main()
        reformatted = json.dumps(self.index(), separators=(",", ":"))
        (self.skills / "index.json").write_text(reformatted)
        self.assertEqual(self.run_main("--check"), (0, ""))

    def test_version_changes_only_with_the_skill(self):
        self.run_main()
        before = {s["name"]: s["version"] for s in self.index()["skills"]}
        self.write("alpha/references/b.md", "changed\n")
        status, err = self.run_main("--check")
        self.assertEqual(status, 1)
        self.assertIn("out of date", err)
        self.run_main()
        after = {s["name"]: s["version"] for s in self.index()["skills"]}
        self.assertNotEqual(before["alpha"], after["alpha"])
        self.assertEqual(before["beta"], after["beta"])

    def test_crlf_checkout_of_text_gets_the_same_version(self):
        (self.root / ".gitattributes").write_text("*.md text\n")
        self.run_main()
        self.write("alpha/references/b.md", "b\r\n")
        self.assertEqual(self.run_main("--check"), (0, ""))

    def test_check_fails_without_an_index(self):
        status, err = self.run_main("--check")
        self.assertEqual(status, 1)
        self.assertIn("out of date", err)

    def test_rejects_a_folder_without_skill_md(self):
        self.write("gamma/notes.md", "x\n")
        status, err = self.run_main()
        self.assertEqual(status, 1)
        self.assertIn("no SKILL.md", err)

    def test_rejects_a_name_that_differs_from_the_folder(self):
        self.write("beta/SKILL.md", skill_md("other"))
        status, err = self.run_main()
        self.assertEqual(status, 1)
        self.assertIn("'other'", err)

    def test_rejects_unclosed_name_without_rewriting_the_index(self):
        self.assertEqual(self.run_main(), (0, ""))
        index = self.skills / "index.json"
        original = index.read_bytes()
        fixture = Path(__file__).parent / "fixtures/unclosed-name/beta/SKILL.md"
        self.write("beta/SKILL.md", fixture.read_text())
        for args in ((), ("--check",)):
            with self.subTest(args=args):
                status, err = self.run_main(*args)
                self.assertEqual(status, 1)
                self.assertIn("beta/SKILL.md: invalid YAML frontmatter", err)
                self.assertEqual(index.read_bytes(), original)

    def test_reports_an_impossible_date_as_invalid_frontmatter(self):
        # The safe loader raises ValueError, not YAMLError, for a date it cannot build.
        self.write("beta/SKILL.md", "---\nname: beta\nmetadata:\n  released: 2026-02-30\n---\n")
        status, err = self.run_main("--check")
        self.assertEqual(status, 1)
        self.assertIn("beta/SKILL.md: invalid YAML frontmatter", err)

    def test_rejects_a_character_yaml_forbids_that_python_splits_lines_on(self):
        # A vertical tab: splitlines() would split on it and the join would make it a newline.
        # With splitlines() this frontmatter would read as the valid "description: a b".
        self.write("beta/SKILL.md", "---\nname: beta\ndescription: a\x0b  b\n---\n")
        for args in ((), ("--check",)):
            with self.subTest(args=args):
                status, err = self.run_main(*args)
                self.assertEqual(status, 1)
                self.assertIn("beta/SKILL.md: invalid YAML frontmatter", err)

    def test_rejects_invalid_whitespace_after_either_fence(self):
        for text in ("---\x0b\nname: beta\n---\n", "---\nname: beta\n---\x0b\n"):
            self.write("beta/SKILL.md", text)
            for args in ((), ("--check",)):
                with self.subTest(text=text, args=args):
                    status, err = self.run_main(*args)
                    self.assertEqual(status, 1)
                    self.assertIn("beta/SKILL.md: missing YAML frontmatter", err)

    def test_rejects_a_bare_carriage_return_after_either_fence(self):
        for text in ("---\rname: beta\n---\n", "---\nname: beta\n---\rbody\n"):
            self.write_bytes("beta/SKILL.md", text.encode())
            for args in ((), ("--check",)):
                with self.subTest(text=text, args=args):
                    status, err = self.run_main(*args)
                    self.assertEqual(status, 1)
                    self.assertIn("beta/SKILL.md: missing YAML frontmatter", err)

    def test_accepts_spaces_tabs_and_crlf_after_a_fence(self):
        self.write_bytes("beta/SKILL.md", b"--- \t\r\nname: beta\r\n---\t\r\n\r\nBody.\r\n")
        self.assertEqual(self.run_main(), (0, ""))

    def test_a_folded_name_reads_the_same_in_a_crlf_checkout(self):
        for ending in (b"\n", b"\r\n"):
            with self.subTest(ending=ending):
                text = b"---\ndescription: x\nname: >\n  beta\n---\nBody.\n"
                self.write_bytes("beta/SKILL.md", text.replace(b"\n", ending))
                self.assertEqual(self.run_main(), (0, ""))

    def test_reports_a_yaml_error_on_one_line_without_its_source(self):
        self.write("beta/SKILL.md", "---\nname: beta\ndescription: [x\n  ::error::injected\n---\n")
        status, err = self.run_main("--check")
        self.assertEqual(status, 1)
        lines = err.splitlines()
        self.assertEqual(len(lines), 1, err)
        self.assertRegex(lines[0], r"beta/SKILL\.md: invalid YAML frontmatter: .+ at line \d+, column \d+$")
        self.assertNotIn("injected", err)

    def test_escapes_control_characters_in_a_message(self):
        self.write("be\nta/SKILL.md", skill_md("be\nta"))
        status, err = self.run_main()
        self.assertEqual(status, 1)
        self.assertTrue(all(line.startswith("error: ") for line in err.splitlines()), err)
        self.assertIn("be\\nta", err)

    def test_refuses_a_symlinked_index_in_both_modes(self):
        outside = self.root / "outside.json"
        outside.write_text("keep\n")
        (self.skills / "index.json").symlink_to(outside)
        for args in ((), ("--check",)):
            with self.subTest(args=args):
                status, err = self.run_main(*args)
                self.assertEqual(status, 1)
                self.assertIn("index.json is a symbolic link", err)
                self.assertEqual(outside.read_text(), "keep\n")
                self.assertTrue((self.skills / "index.json").is_symlink())

    def test_writes_a_new_file_and_leaves_no_temporary_file(self):
        self.assertEqual(self.run_main(), (0, ""))
        self.write("alpha/references/b.md", "changed\n")
        self.assertEqual(self.run_main(), (0, ""))
        self.assertEqual(sorted(p.name for p in self.skills.iterdir() if p.is_file()), ["index.json"])


if __name__ == "__main__":
    unittest.main()
