"""The rollup means in evals/README.md: exact on every Python version, and over the same cases on
both sides of the with-and-without comparison."""

import importlib.util
import unittest
from pathlib import Path
from unittest import mock

SCRIPTS = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("eval_docs", SCRIPTS / "eval-docs.py")
eval_docs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(eval_docs)


class MeanTest(unittest.TestCase):
    def test_sums_exactly(self):
        # A plain left-to-right sum loses the 1.0 here; an exact sum does not.
        self.assertEqual(eval_docs.mean([1e16, 1.0, -1e16]), "0.33")

    def test_empty(self):
        self.assertEqual(eval_docs.mean([]), "n/a")


def row(case, with_score, without_score=""):
    return dict.fromkeys(eval_docs.COLUMNS, "") | {
        "case": case,
        "skill": case.split("/")[0],
        "priority": "medium",
        "attempts_planned": "3",
        "with_attempts": "3",
        "with_passed": "3",
        "with_score": with_score,
        "without_score": without_score,
        "checks": "",
    }


class RollupTest(unittest.TestCase):
    def test_both_means_cover_the_same_cases(self):
        rows = [row("evals/measured", "0.50", "0.25"), row("evals/unmeasured", "1.00")]
        cells = eval_docs.blocks(rows)["plugins"].splitlines()[-1].split("|")
        # The case with no baseline is counted, but left out of both means.
        self.assertEqual([cell.strip() for cell in cells[3:6]], ["2", "0.50", "0.25"])


class DescriptionTest(unittest.TestCase):
    def test_reads_the_yaml_string_without_its_quotes(self):
        cases = {
            "description: plain text": "plain text",
            "description: 'a: b, it''s'": "a: b, it's",
            'description: "a \\"b\\" c"': 'a "b" c',
            "tags: [x]": "",
        }
        for text, expected in cases.items():
            with self.subTest(text), mock.patch.object(eval_docs, "frontmatter", return_value=text):
                self.assertEqual(eval_docs.description("s/c"), expected)


class PassRateTest(unittest.TestCase):
    def test_weights_each_case_by_priority(self):
        # The measuring-runs example: 80% plain, 72% weighted.
        rows = [
            row("a/critical", "") | {"priority": "critical", "with_passed": "1"},
            row("a/high", "") | {"priority": "high"},
            row("a/medium", ""),
            row("a/low", "") | {"priority": "low"},
            row("a/medium-two", "") | {"with_passed": "2"},
        ]
        count, plain, weighted = eval_docs.pass_rates(rows)
        self.assertEqual((count, f"{plain:.0%}", f"{weighted:.0%}"), (5, "80%", "72%"))

    def test_leaves_out_a_row_that_stopped_early(self):
        rows = [row("a/full", ""), row("a/early", "") | {"with_attempts": "2", "with_passed": "0"}]
        self.assertEqual(eval_docs.pass_rates(rows), (1, 1.0, 1.0))

    def test_no_rate_without_a_full_row(self):
        rows = [row("a/early", "") | {"with_attempts": "2"}]
        self.assertIsNone(eval_docs.pass_rates(rows))
        self.assertNotIn("Pass rate", eval_docs.blocks(rows)["headline"])


if __name__ == "__main__":
    unittest.main()
