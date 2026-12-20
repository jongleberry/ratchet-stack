"""Tests for scripts/check-cases.py, each on a small git repository built in a temporary folder."""

import contextlib
import importlib.util
import io
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "check-cases.py"
spec = importlib.util.spec_from_file_location("check_cases", SCRIPT)
check_cases = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check_cases)

CASE = "plugins/agent-journaling/evals/journal/redacts"
PROMPT = """---
description: 'A case.'
tags: [journal, skill-fired]
plugins:
  [
    '../../..',
    '../../../harness/plugins/agent-blackboard',
  ]
---

Do the task.
"""
FIXTURE = """#!/usr/bin/env bash
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../harness/setup.sh" agent-blackboard gh
"""
CASE_YAML = "schema_version: '1.1'\nname: redacts\ncontext:\n  scaffold_script: fixture.sh\n"


class CheckCasesTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        subprocess.run(["git", "init", "-q", str(self.root)], check=True)
        self.write(f"{CASE}/prompt.md", PROMPT)
        self.write(f"{CASE}/fixture.sh", FIXTURE)
        self.write(f"{CASE}/case.yaml", CASE_YAML)
        self.write("plugins/agent-journaling/skills/journal/SKILL.md", "---\nname: journal\ndescription: x\n---\n")

    def write(self, path, text, track=True):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text)
        if track:
            subprocess.run(["git", "-C", str(self.root), "add", "--", path], check=True)

    def errors(self):
        return check_cases.check(self.root)

    def test_a_consistent_case_passes(self):
        self.assertEqual(self.errors(), [])

    def test_untracked_files_do_not_count(self):
        # A draft case with a broken fixture, left untracked, cannot fail the check.
        draft = "plugins/agent-journaling/evals/journal/draft"
        self.write(f"{draft}/prompt.md", "---\ndescription: a: b\n---\n", track=False)
        self.write(f"{draft}/case.yaml", CASE_YAML, track=False)
        self.assertEqual(self.errors(), [])

    def test_no_tracked_cases_fails(self):
        subprocess.run(["git", "-C", str(self.root), "rm", "-q", "--cached", "--", f"{CASE}/prompt.md"], check=True)
        with self.assertRaisesRegex(check_cases.CheckError, "no tracked eval cases"):
            self.errors()

    def test_outside_a_git_checkout_fails(self):
        with tempfile.TemporaryDirectory() as bare:
            with self.assertRaisesRegex(check_cases.CheckError, "git ls-files failed"):
                check_cases.check(bare)

    def test_a_configured_fixture_that_is_not_tracked_is_reported(self):
        self.write(f"{CASE}/case.yaml", CASE_YAML.replace("fixture.sh", "setup-case.sh"))
        self.assertEqual(
            self.errors(), [f"{CASE}: case.yaml names the fixture setup-case.sh, which git does not track"]
        )

    def test_a_fixture_found_through_case_yaml_is_checked(self):
        self.write(f"{CASE}/other.sh", FIXTURE.replace("agent-blackboard", "agent-learnings"))
        self.write(f"{CASE}/case.yaml", CASE_YAML.replace("fixture.sh", "'other.sh'"))
        self.assertEqual(
            self.errors(),
            [f"{CASE}: the fixture connects ['agent-learnings'] over MCP but prompt.md lists ['agent-blackboard']"],
        )

    def test_a_setup_call_with_an_argument_it_cannot_read_is_reported(self):
        for call in ('agent-blackboard "$extra"', "agent-blackboard $SERVICES", "agent-blackboard | tee log"):
            with self.subTest(call=call):
                self.write(f"{CASE}/fixture.sh", FIXTURE.replace("agent-blackboard gh", call))
                [error] = self.errors()
                self.assertIn("could not read the services in the setup.sh call", error)

    def test_a_setup_call_with_an_unknown_argument_is_reported(self):
        self.write(f"{CASE}/fixture.sh", FIXTURE.replace(" gh", " agent-blackbord"))
        self.assertEqual(self.errors(), [f"{CASE}: the setup.sh call has unknown arguments ['agent-blackbord']"])

    def test_comments_around_the_setup_call_are_ignored(self):
        fixture = FIXTURE.replace("bash ", "# setup.sh connects the services.\nbash ").replace(
            "agent-blackboard gh", "agent-blackboard gh # and gh"
        )
        self.write(f"{CASE}/fixture.sh", fixture)
        self.assertEqual(self.errors(), [])

    def test_a_commented_context_still_names_its_fixture(self):
        self.write(f"{CASE}/case.yaml", CASE_YAML.replace("context:", "context: # the fixture").replace("fixture.sh", "gone.sh"))
        self.assertEqual(self.errors(), [f"{CASE}: case.yaml names the fixture gone.sh, which git does not track"])

    def test_a_scaffold_script_it_cannot_read_is_reported(self):
        self.write(f"{CASE}/case.yaml", "name: redacts\ncontext: {scaffold_script: fixture.sh}\n")
        self.assertEqual(self.errors(), [f"{CASE}: could not read context.scaffold_script in case.yaml"])

    def test_a_fixture_needs_exactly_one_setup_call(self):
        self.write(f"{CASE}/fixture.sh", "#!/usr/bin/env bash\n")
        self.assertEqual(self.errors(), [f"{CASE}: expected one setup.sh call, found 0"])

    def test_cli_connects_nothing_over_mcp(self):
        self.write(f"{CASE}/fixture.sh", FIXTURE.replace("agent-blackboard gh", "--cli agent-blackboard"))
        self.write(f"{CASE}/prompt.md", PROMPT.replace("plugins:\n  [\n    '../../..',\n    '../../../harness/plugins/agent-blackboard',\n  ]\n", ""))
        self.assertEqual(self.errors(), [])

    def test_no_session_still_connects_over_mcp(self):
        self.write(f"{CASE}/fixture.sh", FIXTURE.replace("agent-blackboard gh", "--no-session agent-blackboard gh"))
        self.assertEqual(self.errors(), [])

    def test_mcp_needs_the_plugin_under_test(self):
        self.write(f"{CASE}/prompt.md", PROMPT.replace("    '../../..',\n", ""))
        self.assertEqual(self.errors(), [f"{CASE}: plugins: must list the plugin under test, '../../..'"])

    def test_missing_or_unclosed_frontmatter_is_reported(self):
        for text in ("No frontmatter.\n", "---\nname: journal\ndescription: x\n"):
            with self.subTest(text=text):
                self.write("plugins/agent-journaling/skills/journal/SKILL.md", text)
                self.assertEqual(
                    self.errors(),
                    [
                        "plugins/agent-journaling/skills/journal/SKILL.md has no frontmatter: "
                        "a --- line at the top and a closing --- line"
                    ],
                )

    def test_fences_may_end_in_spaces_or_tabs(self):
        self.write(
            "plugins/agent-journaling/skills/journal/SKILL.md",
            "--- \t\nname: journal\ndescription: 'x'\n---  \nText.\n",
        )
        self.assertEqual(self.errors(), [])

    def test_an_unquoted_value_with_a_colon_is_reported(self):
        self.write(f"{CASE}/prompt.md", PROMPT.replace("'A case.'", "A case: broken"))
        [error] = self.errors()
        self.assertIn(f"{CASE}/prompt.md has an unquoted frontmatter value", error)


class ListedPluginsTest(unittest.TestCase):
    def plugins(self, body):
        return check_cases.listed_plugins(f"---\n{body}\n---\nText.\n")

    def test_reads_flow_and_block_lists(self):
        self.assertEqual(self.plugins("plugins: ['a', \"b\"] # note"), ["a", "b"])
        self.assertEqual(self.plugins("plugins:\n  [\n    a,\n    'b',\n  ]"), ["a", "b"])
        self.assertEqual(self.plugins("plugins:\n  - a # note\n\n  # c\n  - 'b'\nmax_turns: 3"), ["a", "b"])
        self.assertEqual(self.plugins("max_turns: 3"), [])
        self.assertEqual(self.plugins("plugins: # stand-ins\n  - a"), ["a"])

    def test_ignores_text_outside_the_frontmatter(self):
        self.assertEqual(check_cases.listed_plugins("---\nmax_turns: 3\n---\nplugins: [a]\n"), [])

    def test_rejects_a_malformed_list(self):
        for body, message in [
            ("plugins: [a, b", "no closing ]"),
            ("plugins:\n  [\n    a,\nmax_turns: 3", "no closing ]"),
            ("plugins: [a] b", "text after its closing ]"),
            ("plugins: [a],", "text after its closing ]"),
            ("plugins: a", "is not a list"),
            ("plugins: [[a], b]", "not a string"),
            ("plugins: [{a: 1}]", "not a string"),
            ("plugins: ['a, b]", "unclosed quote"),
            ("plugins:\n  - [a]", "not a string"),
        ]:
            with self.subTest(body=body):
                with self.assertRaisesRegex(check_cases.CheckError, message):
                    self.plugins(body)


class QuoteProblemTest(unittest.TestCase):
    def problem(self, *lines):
        return check_cases.quote_problem(list(lines))

    def test_accepts(self):
        for lines in [
            ("description: plain text",),
            ("description: 'it''s quoted'",),
            ("description: 'quoted' # it's a comment",),
            ("description: 'quoted'   ",),
            ('description: "a: b # c"',),
            ("description: >", "  a: b"),
            ("tags: [a, b]",),
            ("description: 'wraps", "  onto the next line'"),
            ("# a comment: with a colon",),
            ("description:", "  - item"),
        ]:
            with self.subTest(lines=lines):
                self.assertFalse(self.problem(*lines))

    def test_rejects(self):
        for lines in [
            ("description: a: b",),
            ("description: a #b",),
            ("description: plain", "  wraps: here"),
            ("description: 'it's not doubled'",),
            ("description: 'ends early' text # it's",),
            ("allowed-tools: a: b",),
            ("description: >", "  a: b", "allowed-tools: Read", "  wraps: here"),
        ]:
            with self.subTest(lines=lines):
                self.assertTrue(self.problem(*lines))


class MainTest(unittest.TestCase):
    def test_prints_one_error_line_and_exits_1(self):
        err = io.StringIO()
        with tempfile.TemporaryDirectory() as bare, contextlib.redirect_stderr(err):
            self.assertEqual(check_cases.main(["check-cases.py", bare]), 1)
        [line] = err.getvalue().splitlines()
        self.assertTrue(line.startswith("::error::git ls-files failed in "), line)


if __name__ == "__main__":
    unittest.main()
