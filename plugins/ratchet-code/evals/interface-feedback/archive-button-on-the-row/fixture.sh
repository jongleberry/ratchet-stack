#!/usr/bin/env bash
# Copies a small synthetic inbox app into the workspace.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp -R "$here/repo/." .
