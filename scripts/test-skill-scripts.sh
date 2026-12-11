#!/usr/bin/env bash
# Runs the tests of every script bundled in a skill (plugins/<plugin>/skills/<skill>/tests/test_*.py) under
# coverage.py, and fails below 100% line and branch coverage of plugins/*/skills/*/scripts. The scripts themselves use
# only the Python standard library; coverage.py is a test-time tool, pinned in pyproject.toml and
# uv.lock, and run through uv. Then runs the tests of this repository's own check scripts
# (scripts/tests/test_*.py), which the coverage floor does not cover.
set -euo pipefail

cd "$(dirname "$0")/.."
coverage=(uv run --locked coverage)
"${coverage[@]}" erase
for tests in plugins/*/skills/*/tests; do
  "${coverage[@]}" run --append -m unittest discover --start-directory "$tests" \
    --top-level-directory "$tests"
done
"${coverage[@]}" report
uv run --locked python -m unittest discover --start-directory scripts/tests \
  --top-level-directory scripts/tests
