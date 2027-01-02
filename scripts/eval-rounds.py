#!/usr/bin/env python3
"""Runs the eval suite in rounds, two attempts and then one at a time, and stops each case once
the attempts left cannot change its verdict against its priority target, as the `eval-suites` skill's references/measuring-runs.md
("Stopping early") describes. Runs one plugin, and writes the merged result to
latest-<plugin>.json in EVAL_RESULTS_DIR (default: evals/results).

Usage: scripts/eval-rounds.py --plugin plugins/<plugin> [--dry-run] [skill ...]
       (default: every skill of the plugin; scripts/run-evals.sh calls it once per plugin)
Reads EVAL_MODEL, EVAL_JUDGE_MODEL, EVAL_CONCURRENCY, EVAL_FLAGS, EVAL_RESULTS_DIR as scripts/run-evals.sh does,
and EVAL_MAX_COST_USD as a cost ceiling for this plugin's run.
"""
import concurrent.futures
import copy
import json
import os
import re
import shlex
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "plugins/ratchet-workflows/skills/eval-suites/scripts"))
sys.path.insert(0, str(ROOT / "scripts"))
from eval_stats import TARGETS, verdict  # noqa: E402
from neutral_cases import Stage  # noqa: E402  # importable only after the sys.path setup above

RESULTS = os.environ.get("EVAL_RESULTS_DIR") or "evals/results"
# Attempts a case gets when it never stops early. The driver owns this number: the runner's
# `runsPerCase` is not read, since a runner that reported the round's --runs there would make
# every case look finished after its first round.
PLANNED = 3
# Attempts in the first round, so no verdict rests on one attempt.
MINIMUM = 2
PRIORITY_TAGS = {"priority-critical": "critical", "priority-high": "high", "priority-low": "low"}
OWNED_FLAGS = {"--runs", "--json", "--ablation", "--case", "--concurrency", "-j", "--max-cost-usd"}


# Decisions: pure functions over parsed results.


def priority(prompt_text):
    """critical, high, medium, or low, from the priority-* tag in a prompt.md frontmatter. Raises
    ValueError for two tags or an unknown one, as scripts/check-evals.sh and scripts/eval-docs.py
    reject them: a mistyped tag must not run the case against the medium target."""
    match = re.match(r"---[ \t]*\n(.*?)\n---[ \t]*(?:\n|$)", prompt_text, re.S)  # as scripts/check-cases.py reads it
    found = re.findall(r"priority-[A-Za-z0-9_-]+", match[1] if match else "")
    if len(found) > 1 or any(tag not in PRIORITY_TAGS for tag in found):
        raise ValueError(f"priority tags {found}; use at most one of {', '.join(PRIORITY_TAGS)}")
    return PRIORITY_TAGS[found[0]] if found else "medium"


def skill_of(case):
    """The skill a case belongs to: the parent directory of the case directory."""
    return Path(case["dir"]).parent.name


def attempt_passed(run):
    """An attempt passes when it has no error and every grader but `skill-fired` passed. Loading
    is its own layer with its own target, so it does not decide a case's verdict."""
    graders = [g for g in run.get("graders") or [] if g["name"] != "skill-fired"]
    return run.get("error") is None and bool(graders) and all(g["passed"] for g in graders)


def merge(rounds):
    """One result in the runner's schema from a list of results, round 1 first. Each case keeps
    round 1's fields; its `arms.with` is the concatenation of its runs across rounds."""
    merged = copy.deepcopy(rounds[0])
    by_dir = {case["dir"]: case for case in merged["cases"]}
    for result in rounds[1:]:
        merged["costUsd"] += result.get("costUsd") or 0
        merged["durationSeconds"] = merged.get("durationSeconds", 0) + result.get(
            "durationSeconds", 0
        )
        merged["partial"] = bool(merged.get("partial") or result.get("partial"))
        for case in result["cases"]:
            if case["dir"] in by_dir:
                by_dir[case["dir"]]["arms"]["with"].extend(case["arms"]["with"])
    return merged


def tally(merged, priorities):
    """Per case dir: (passed, run, planned, target, verdict)."""
    out = {}
    for case in merged["cases"]:
        runs = case["arms"]["with"]
        passed = sum(attempt_passed(run) for run in runs)
        target = TARGETS[priorities[case["dir"]]]
        out[case["dir"]] = (passed, len(runs), PLANNED, target, verdict(passed, len(runs), PLANNED, target))
    return out


def undecided(merged, priorities):
    """The cases that still need an attempt."""
    counts = tally(merged, priorities)
    return [
        case
        for case in merged["cases"]
        if counts[case["dir"]][4] == "undecided" and counts[case["dir"]][1] < counts[case["dir"]][2]
    ]


def covers(result, case):
    """Whether an invocation for one case wrote a result holding that case."""
    return result is not None and any(c["dir"] == case["dir"] for c in result["cases"])


def split_budget(max_cost, spent, invocations):
    """The --max-cost-usd for each of a round's invocations, or None when there is no ceiling."""
    if max_cost is None:
        return None
    return max(0.0, max_cost - spent) / invocations


# The stand-in MCP servers that agent-journaling's cases list in `plugins:`, and their tools. Only
# that plugin's run starts them or grants their tools.
SERVICE_PLUGIN = "agent-journaling"
SERVICE_TOOLS = [
    "mcp__plugin_agent-learnings_agent-learnings__*",
    "mcp__plugin_agent-blackboard_agent-blackboard__*",
]


def allowed_tools(plugin):
    """Bash for every plugin, and the stand-in services' tools for agent-journaling only."""
    return ["Bash", *(SERVICE_TOOLS if Path(plugin).name == SERVICE_PLUGIN else [])]


def base_command(env, runs, plugin):
    """The `claude plugin eval` command scripts/run-evals.sh builds, up to the per-round flags."""
    return [
        "claude", "plugin", "eval", plugin,
        "--trust-plugin",
        "--scaffold",
        "--model", env.get("EVAL_MODEL") or "sonnet",
        "--judge-model", env.get("EVAL_JUDGE_MODEL") or "opus",
        "--ablation", "none",
        "--no-publish",
        "--keep-temp",
        *(["--allow-real-servers"] if Path(plugin).name == SERVICE_PLUGIN else []),
        "--runs", str(runs),
        *shlex.split(env.get("EVAL_FLAGS") or ""),
    ]  # fmt: skip


def round_command(env, plugin, json_path, concurrency, budget, tags, case=None):
    """One invocation of a round: the first round, which has no --case, runs MINIMUM attempts, and
    a later one runs one. --allow-tools and --tag take lists, so --tag goes last."""
    command = base_command(env, MINIMUM if case is None else 1, plugin) + ["--concurrency", str(concurrency), "--json", json_path]
    if budget is not None:
        command += ["--max-cost-usd", f"{budget:.4f}"]
    if case is not None:
        command += ["--case", case]
    command += ["--allow-tools", *allowed_tools(plugin)]
    return command + (["--tag", *tags] if tags else [])


def refusal(env):
    """Why the driver must not run with this environment, or None."""
    if (env.get("EVAL_ABLATION") or "none") == "with-without":
        return (
            "EVAL_ABLATION=with-without: a two-arm run quotes a gap between the arms, so it runs "
            "every attempt. Run scripts/run-evals.sh without EVAL_STOP_EARLY."
        )
    owned = sorted(OWNED_FLAGS & {flag.split("=")[0] for flag in shlex.split(env.get("EVAL_FLAGS") or "")})
    if owned:
        return f"EVAL_FLAGS sets {', '.join(owned)}, which the driver sets itself for each round."
    return None


# Effects: running the runner and reading its files.


def invoke(command, json_path, stage):
    """Runs one invocation and returns its parsed JSON with the cases' real names, or None when it
    wrote none. The runner exits 1 when a case scores below its threshold, which is a normal result."""
    path = ROOT / json_path
    path.unlink(missing_ok=True)
    # scripts/run-evals.sh sets the same dead registry; a direct run of this file needs it too.
    env = {**os.environ, "npm_config_registry": "http://127.0.0.1:9/"}
    completed = subprocess.run(command, cwd=ROOT, env=env)
    if not path.exists():
        print(f"{shlex.join(command)} exited {completed.returncode} and wrote no {json_path}")
        return None
    return stage.restore(json.loads(path.read_text()))


def read_priorities(cases, plugin):
    priorities = {}
    for case in cases:
        prompt = ROOT / plugin / "evals" / Path(*Path(case["dir"]).parts[-2:]) / "prompt.md"
        try:
            priorities[case["dir"]] = priority(prompt.read_text() if prompt.exists() else "")
        except ValueError as error:
            sys.exit(f"{prompt}: {error}")
    return priorities


def finish(rounds, priorities, name, message=None):
    """Writes the merged result and returns the exit code: 1 when the run stopped short or a case
    missed its target, as `claude plugin eval` exits 1 for a case below its threshold."""
    merged = merge(rounds)
    (ROOT / RESULTS / f"latest-{name}.json").write_text(json.dumps(merged, indent=2) + "\n")
    counts = tally(merged, priorities) if priorities else {}
    ran = sum(count[1] for count in counts.values())
    full = sum(count[2] for count in counts.values())
    print(f"{ran} attempts run of {full} a full run would use; total cost ${merged['costUsd']:.2f}")
    if message:
        print(message, file=sys.stderr)
        return 1
    missed = sorted(case for case, count in counts.items() if count[4] == "missed")
    if missed:
        print(f"{len(missed)} missed their target: {' '.join(missed)}", file=sys.stderr)
        return 1
    return 0


def main(argv, env):
    if len(argv) < 2 or argv[0] != "--plugin":
        print("usage: eval-rounds.py --plugin plugins/<plugin> [--dry-run] [skill ...]", file=sys.stderr)
        return 2
    plugin = argv[1].rstrip("/")
    name = Path(plugin).name
    argv = argv[2:]
    dry_run = "--dry-run" in argv
    skills = [arg for arg in argv if arg != "--dry-run"]
    reason = refusal(env)
    if reason:
        print(reason, file=sys.stderr)
        return 2
    max_cost = float(env["EVAL_MAX_COST_USD"]) if env.get("EVAL_MAX_COST_USD") else None
    concurrency = int(env.get("EVAL_CONCURRENCY") or 6)

    first = round_command(env, plugin, f"{RESULTS}/round-1-{name}.json", concurrency, max_cost, skills)
    if dry_run:
        print(shlex.join(first))
        return 0
    with Stage(ROOT / plugin) as stage:
        try:
            return run_rounds(env, plugin, name, skills, concurrency, max_cost, stage)
        finally:
            stage.keep_reports()


def run_rounds(env, plugin, name, skills, concurrency, max_cost, stage):
    """Runs the rounds on the stage's copy of the plugin, whose case folders have neutral names."""
    copy_of = str(stage.plugin)
    first = round_command(env, copy_of, f"{RESULTS}/round-1-{name}.json", concurrency, max_cost, skills)
    result = invoke(first, f"{RESULTS}/round-1-{name}.json", stage)
    if result is None:
        print("Round 1 failed without writing its results.", file=sys.stderr)
        return 1
    rounds = [result]
    priorities = read_priorities(result["cases"], plugin)
    number, ran = 1, len(result["cases"])
    while True:
        merged = merge(rounds)
        left = undecided(merged, priorities)
        decided = len(merged["cases"]) - len(left)
        print(f"round {number}: {ran} cases run, {decided} of {len(merged['cases'])} decided")
        if merged.get("partial"):
            return finish(rounds, priorities, name, f"Round {number} stopped partway (partial: true).")
        if not left:
            return finish(rounds, priorities, name)
        if max_cost is not None and merged["costUsd"] >= max_cost:
            names = " ".join(case["name"] for case in left)
            return finish(rounds, priorities, name, f"EVAL_MAX_COST_USD reached; undecided: {names}")

        number, ran = number + 1, len(left)
        budget = split_budget(max_cost, merged["costUsd"], len(left))
        jobs = []
        for case in left:
            path = f"{RESULTS}/round-{number}-{skill_of(case)}-{case['name']}.json"
            neutral = stage.neutral[(skill_of(case), case["name"])]
            jobs.append((round_command(env, copy_of, path, 1, budget, [skill_of(case)], neutral), path, stage))
        with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as pool:
            results = list(pool.map(lambda job: invoke(*job), jobs))
        rounds += [r for r in results if r is not None]
        failed = [case["name"] for case, r in zip(left, results) if not covers(r, case)]
        if failed:
            return finish(rounds, priorities, name, f"Round {number} failed for: {' '.join(failed)}")


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:], os.environ))
