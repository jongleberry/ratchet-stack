#!/usr/bin/env bash
set -euo pipefail
out="${1:?output dir}"
(cd "$out" && find . -name '*.html' | sort) > "$out/sitemap.txt"
