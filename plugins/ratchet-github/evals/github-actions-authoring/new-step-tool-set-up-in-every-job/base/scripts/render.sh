#!/usr/bin/env bash
set -euo pipefail
out="${1:?output dir}"
mkdir -p "$out"
cp -R pages/. "$out/"
