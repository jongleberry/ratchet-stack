"""Haiku's results sit beside Sonnet's in evals/cases.csv and never change a Sonnet number."""

import importlib.util
import os
import subprocess
import unittest
from pathlib import Path
from unittest import mock

SCRIPTS = Path(__file__).resolve().parents[1]


def load(name):
    spec = importlib.util.spec_from_file_location(name.replace("-", "_"), SCRIPTS / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


docs, summary, ceiling = load("eval-docs"), load("eval-summary"), load("ceiling_cases")


def attempt(answer, fired=True):
    graders = [{"name": "outcome", "passed": answer}, {"name": "skill-fired", "passed": fired}]
    return {"error": None, "costUsd": 0.03, "judgeCostUsd": 0.01, "graders": graders}


def run(model, with_runs, without_runs=()):
    arms = {"with": with_runs} | ({"without": list(without_runs)} if without_runs else {})
    data = {"startedAt": "2027-01-02T00:00:00Z", "claudeVersion": "2.1.358",
            "suite": {"modelOverride": model, "judgeModel": "opus"}}  # fmt: skip
    return {"runsPerCase": 3, "arms": arms, "aggregates": {"scoreWithout": 0.5}}, data


def row(**values):
    return dict.fromkeys(docs.COLUMNS, "") | {"case": "s/c", "skill": "s", "target": "60"} | values


class RecordTest(unittest.TestCase):
    def test_haiku_fills_only_its_own_columns(self):
        before = row(with_passed="3", with_attempts="3", without_passed="3", agent_model="sonnet")
        case, data = run("haiku", [attempt(True), attempt(True), attempt(False, fired=False)], [attempt(False)] * 3)
        after = summary.record(before, case, data, "abc1234")
        changed = {column for column in after if after[column] != before[column]}
        self.assertTrue(all(column.startswith("haiku_") for column in changed), changed)
        self.assertEqual(set(after), set(docs.COLUMNS))
        self.assertEqual(
            [after[f"haiku_{c}"] for c in ("with_passed", "with_attempts", "loaded", "loaded_passed",
                                           "without_passed", "without_attempts", "cost_total", "cost_judge")],
            ["2", "3", "2", "2", "0", "3", "0.1800", "0.0600"],
        )  # fmt: skip

    def test_sonnet_keeps_the_haiku_columns(self):
        before = row(haiku_with_passed="2", haiku_with_attempts="3")
        case, data = run("sonnet", [attempt(True)] * 3, [attempt(False)] * 3)
        after = summary.record(before, case, data, "abc1234")
        self.assertEqual((after["haiku_with_passed"], after["with_passed"]), ("2", "3"))
        self.assertEqual((after["agent_model"], after["without_score"]), ("sonnet", "0.50"))

    def test_haiku_is_not_recorded_without_every_attempt_of_both_arms(self):
        for with_runs, without_runs in ((3, 0), (2, 3), (3, 2)):
            with self.subTest(with_runs=with_runs, without_runs=without_runs):
                case, data = run("haiku", [attempt(True)] * with_runs, [attempt(True)] * without_runs)
                self.assertIsNone(summary.record(row(), case, data, "abc1234"))

    def test_a_sonnet_run_of_one_arm_keeps_the_earlier_baseline(self):
        before = row(without_passed="1", without_attempts="3")
        case, data = run("sonnet", [attempt(True)] * 3)
        self.assertEqual(summary.record(before, case, data, "abc1234")["without_passed"], "1")


class RunnerTest(unittest.TestCase):
    def test_ceiling_refuses_a_case_filter(self):
        for flags in ("--case x", "--runs 1 --case=x"):
            with self.subTest(flags):
                env = {"PATH": os.environ["PATH"], "EVAL_CEILING": "1", "EVAL_FLAGS": flags}
                done = subprocess.run(
                    ["bash", str(SCRIPTS / "run-evals.sh")], env=env, capture_output=True, text=True
                )
                self.assertEqual(done.returncode, 2)
                self.assertIn("EVAL_CEILING picks the cases", done.stderr)


class ResultTest(unittest.TestCase):
    def test_judges_each_arm_against_the_target(self):
        cases = {
            ("3", "1"): "helps",
            ("2", "2"): "passes unaided",
            ("1", "0"): "misses",
            ("1", "3"): "worse with it",
        }
        for (with_passed, without_passed), expected in cases.items():
            with self.subTest(expected):
                values = {"haiku_with_passed": with_passed, "haiku_with_attempts": "3",
                          "haiku_without_passed": without_passed, "haiku_without_attempts": "3"}  # fmt: skip
                self.assertEqual(docs.haiku_result(row(**values)), expected)

    def test_is_empty_until_both_arms_ran(self):
        self.assertEqual(docs.haiku_result(row(haiku_with_passed="3", haiku_with_attempts="3")), "")


class TableTest(unittest.TestCase):
    def setUp(self):
        self.rows = [
            row(case="s/a", ceiling="yes", haiku_result="helps"),
            row(case="s/b", ceiling="yes", haiku_result="passes unaided", checks="Guard: stays out"),
            row(case="s/c", ceiling="yes", haiku_result="worse with it", checks="Guard: stays out"),
            row(case="s/d", ceiling="yes"),
            row(case="s/e", ceiling="no", haiku_result="misses"),
        ]

    def test_counts_ceiling_cases_and_keeps_guards_apart(self):
        cells = [cell.strip() for cell in docs.haiku_table(self.rows).splitlines()[-1].split("|")[1:-1]]
        self.assertEqual(cells, ["All", "4", "1", "0", "0", "0", "1 of 2 held", "1"])

    def test_lists_every_case_with_a_result(self):
        self.rows[0] |= {"haiku_loaded": "0", "haiku_with_attempts": "3"}
        table = docs.haiku_cases_table(self.rows).splitlines()
        self.assertEqual(len(table), 2 + 4)
        self.assertIn("| 0 of 3 | not measured | helps |", table[2])
        self.assertIn("passes unaided (guard)", table[3])


class SelectTest(unittest.TestCase):
    def test_leaves_out_cases_already_run_unless_asked_for_all(self):
        rows = [
            row(case="s/new", ceiling="yes"),
            row(case="s/done", ceiling="yes", haiku_without_attempts="3"),
            row(case="s/gap", ceiling="no"),
            row(case="t/other", skill="t", ceiling="yes"),
        ]
        with mock.patch.object(ceiling.docs, "plugin_of", return_value="p"):
            self.assertEqual(ceiling.select(rows, "1", "p", ["s"]), ["new"])
            self.assertEqual(ceiling.select(rows, "all", "p"), ["new", "done", "other"])
            self.assertEqual(ceiling.select(rows, "all", "q"), [])


if __name__ == "__main__":
    unittest.main()
