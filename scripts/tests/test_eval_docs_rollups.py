"""The rollup means in evals/README.md: exact on every Python version, and over the same cases on
both sides of the with-and-without comparison."""

import importlib.util
import unittest
from pathlib import Path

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


if __name__ == "__main__":
    unittest.main()
