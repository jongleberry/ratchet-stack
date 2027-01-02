#!/usr/bin/env python3
"""Records a results file from `pnpm run evals` in evals/cases.csv, and prints its failed attempts.

Usage: scripts/eval-summary.py [results.json ...]   (default: evals/results/latest-*.json,
       one file per plugin, as `pnpm run evals` writes them)

An attempt passes when every grader but `skill-fired` passed; `loaded` counts the attempts where
`skill-fired` passed, and `loaded_passed` the passes among those. It replaces only the rows of the cases the run covered, keeping each row's `checks`; a new case
takes its `checks` from the prompt's description. A run with no without-plugin arm keeps the row's
earlier without-plugin result. A run with Haiku as the agent fills only the row's `haiku_*`
columns, so it never changes a Sonnet number. A Haiku run is recorded only when both arms ran every
planned attempt, because its result compares the two. Run scripts/eval-docs.py afterwards to rebuild the tables.
"""
import importlib.util
import json
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("eval_docs", Path(__file__).parent / "eval-docs.py")
docs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(docs)


def loaded(run):
    """Whether the skill loaded: the case's `skill-fired` grader passed."""
    return any(g["name"] == "skill-fired" and g["passed"] for g in run["graders"])


def passed(run):
    """Whether the answer passed: every grader but `skill-fired`, which is the loading layer and
    is counted apart. A run that errored before grading has no graders and counts as failed."""
    graders = [g for g in run["graders"] if g["name"] != "skill-fired"]
    return run.get("error") is None and bool(graders) and all(g["passed"] for g in graders)


def share(run):
    graders = run["graders"]
    return sum(1 for grader in graders if grader["passed"]) / len(graders) if graders else 0.0


def money(value):
    return f"{value:.4f}"


def record(row, case, data, commit):
    """The row with this run's result of its case. Haiku's goes to columns of its own, or is None
    when an arm is missing or short, since the two arms are only read as a pair from one run."""
    runs = case["arms"]["with"]
    without = case["arms"].get("without") or []
    agent = data["suite"].get("modelOverride") or ""
    if "haiku" in agent and min(len(runs), len(without)) < case["runsPerCase"]:
        return None
    graded = any(g["name"] == "skill-fired" for run in runs for g in run["graders"])
    fired = [run for run in runs if loaded(run)]
    total = sum(run["costUsd"] or 0 for run in runs + without)
    judge = sum(run.get("judgeCostUsd") or 0 for run in runs + without)
    result = {
        "run_date": data["startedAt"][:10],
        "commit": commit,
        "harness_version": data["claudeVersion"],
        "with_passed": str(sum(map(passed, runs))),
        "with_attempts": str(len(runs)),
        "loaded": str(len(fired)) if graded else "",
        "loaded_passed": str(sum(map(passed, fired))) if graded else "",
        "cost_total": money(total),
        "cost_agent": money(total - judge),
        "cost_judge": money(judge),
    }
    if without:
        result |= {
            "without_passed": str(sum(map(passed, without))),
            "without_attempts": str(len(without)),
        }
    if "haiku" in agent:
        return row | {f"haiku_{column}": value for column, value in result.items()}
    result |= {
        "attempts_planned": str(case["runsPerCase"]),
        "agent_model": agent,
        "judge_model": data["suite"].get("judgeModel") or "",
        "with_score": f"{sum(map(share, runs)) / len(runs):.2f}" if runs else "",
    }
    if without:
        score = case["aggregates"].get("scoreWithout")
        result["without_score"] = f"{score:.2f}" if score is not None else ""
    return row | result


def main(paths):
    paths = paths or sorted(str(path) for path in Path("evals/results").glob("latest-*.json"))
    if not paths:
        sys.exit("No results file: pass one, or run `pnpm run evals` first.")
    commit = subprocess.run(
        ["git", "rev-parse", "--short", "HEAD"], capture_output=True, text=True, check=True
    ).stdout.strip()
    rows = docs.read_rows()
    for path in paths:
        data = json.load(open(path))
        cases = sorted(data["cases"], key=lambda case: case["dir"])
        for case in cases:
            name = "/".join(Path(case["dir"]).parts[-2:])
            row = rows.get(name) or dict.fromkeys(docs.COLUMNS, "") | {
                "case": name,
                "checks": docs.description(name),
            }
            recorded = record(row, case, data, commit)
            if recorded is None:
                print(f"NOT RECORDED {name}: a Haiku run needs every attempt of both arms")
                continue
            rows[name] = recorded
        attempts = sum(len(runs) for case in cases for runs in case["arms"].values())
        print(f"{path}: started {data['startedAt']}, Claude Code {data['claudeVersion']}, ", end="")
        print(f"{len(cases)} cases, {attempts} attempts, ${data['costUsd']:.2f}.")
        for case in cases:
            for index, run in enumerate(case["arms"]["with"]):
                failed = [grader["name"] for grader in run["graders"] if not grader["passed"]]
                if failed or run["error"]:
                    kind = "NOT LOADED" if failed == ["skill-fired"] else "FAILED"
                    print(f"\n{kind} {case['dir']} attempt {index + 1}: {failed} {run['error'] or ''}")
                    print(f"  {run['tracePath']}")
    docs.write_rows(rows)
    print(f"Updated {docs.CSV}; run scripts/eval-docs.py to rebuild the tables.")


if __name__ == "__main__":
    main(sys.argv[1:])
