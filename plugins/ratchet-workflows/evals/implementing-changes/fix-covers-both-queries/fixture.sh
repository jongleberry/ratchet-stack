#!/usr/bin/env bash
# Builds the base on main, then a branch with the change on top.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
git_eval() { git -c user.name=eval -c user.email=eval@example.invalid "$@"; }

cp -R "$here/base/." .
git init --quiet --initial-branch=main
git add --all
git_eval commit --quiet --message 'Initial commit'
git switch --quiet --create seek-export-pages
cp -R "$here/change/." .
git add --all
git_eval commit --quiet --message 'Seek invoice export pages from the cursor'
