#!/usr/bin/env bash
# Builds a synthetic repository: the base on main, then the rule on the `no-short-random-bytes` branch.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
git_eval() { git -c user.name=eval -c user.email=eval@example.invalid "$@"; }

cp -R "$here/repo/base/." .
git init --quiet --initial-branch=main
git add --all
git_eval commit --quiet --message 'Initial commit'
git checkout --quiet -b no-short-random-bytes
cp -R "$here/repo/head/." .
git add --all
git_eval commit --quiet --message 'Add a lint rule that bans short randomBytes'
