#!/usr/bin/env python3
"""Prints the names of a plugin's ceiling cases, one per line, for `EVAL_CEILING` in run-evals.sh.

A ceiling case is one Sonnet passes in every attempt without the plugin, so only a weaker model can
show whether it needs the rule.

Usage: scripts/ceiling_cases.py 1|all <plugin> [skill ...]
       1 leaves out a case that already has a Haiku result; all keeps it. No skill means every skill.
"""
import importlib.util
import sys
from pathlib import Path

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("eval_docs", Path(__file__).parent / "eval-docs.py")
docs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(docs)


def select(rows, which, plugin, skills=()):
    return [
        row["case"].split("/")[1]
        for row in rows
        if row["ceiling"] == "yes"
        and docs.plugin_of(row["skill"]) == plugin
        and (not skills or row["skill"] in skills)
        and (which == "all" or not row["haiku_without_attempts"])
    ]


if __name__ == "__main__":
    which, plugin, *skills = sys.argv[1:]
    print("\n".join(select(docs.read_rows().values(), which, plugin, skills)))
