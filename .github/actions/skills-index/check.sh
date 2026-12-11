#!/usr/bin/env bash
# The skills-index action's check: fails when an index is missing or out of date, and then prints,
# as a workflow error annotation, the command that rewrites it.
# Environment: DIRS (the action's dirs input), GITHUB_ACTION_PATH, ACTION_REPO and ACTION_REF
# (empty for a local action), and uv on PATH. test_check.py runs it end to end.
set -euo pipefail

# Unquoted on purpose: the input is a space-separated list that may hold globs.
dirs=()
regenerate_dirs=()
# shellcheck disable=SC2086
for dir in $DIRS; do
  case "$dir" in
    /* | [A-Za-z]:[/\\]*)
      # Absolute, including a Windows drive path such as D:/checkout/skills.
      dirs+=("$dir")
      printf -v arg '%q' "$dir"
      ;;
    *)
      dirs+=("$PWD/$dir")
      printf -v arg '"$workdir"/%q' "$dir"
      ;;
  esac
  regenerate_dirs+=("$arg")
done
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
cd "$scratch"
# uv makes the environment and installs the parser only if its hash matches requirements.txt;
# uv run finds the environment's interpreter on Linux, macOS, and Windows alike.
pip_args=(--require-hashes --no-deps --only-binary=:all:)
uv venv --quiet .venv
uv pip install --quiet --python .venv "${pip_args[@]}" -r "$GITHUB_ACTION_PATH/requirements.txt"
if uv run --quiet --no-project --python .venv python -I "$GITHUB_ACTION_PATH/skills_index.py" --check "${dirs[@]}"; then
  exit 0
fi
# The repair runs from the directory this step ran in, so relative dirs name the same folders.
setup='workdir=$PWD && scratch=$(mktemp -d) && (trap '\''rm -rf -- "$scratch"'\'' EXIT; cd "$scratch"'
if [ -n "$ACTION_REPO" ] && [ -n "$ACTION_REF" ]; then
  # Downloaded files are checked against the ones this check ran, before either is used.
  url="https://raw.githubusercontent.com/$ACTION_REPO/$ACTION_REF/.github/actions/skills-index"
  # sha256sum is missing on macOS, so the sums are taken and checked with Python through uv.
  sums=$(cd "$GITHUB_ACTION_PATH" && uv run --quiet --no-project python -I -c 'import hashlib, sys; print(" ".join(f + " " + hashlib.sha256(open(f, "rb").read()).hexdigest() for f in sys.argv[1:]))' skills_index.py requirements.txt)
  verify='import hashlib, sys; a = sys.argv[1:]; bad = [f for f, h in zip(a[::2], a[1::2]) if hashlib.sha256(open(f, "rb").read()).hexdigest() != h]; sys.exit("checksum mismatch: " + " ".join(bad) if bad else 0)'
  setup="$setup && curl -fsSLO $url/skills_index.py && curl -fsSLO $url/requirements.txt"
  setup="$setup && uv run --quiet --no-project python -I -c '$verify' $sums"
  generator=skills_index.py
  requirements=requirements.txt
  guidance='Regenerate the index from an external temporary directory'
else
  generator='"$workdir"/.github/actions/skills-index/skills_index.py'
  requirements='"$workdir"/.github/actions/skills-index/requirements.txt'
  guidance='Regenerate the index from an external temporary directory using a trusted checkout'
fi
message="If the errors above name invalid frontmatter, fix that SKILL.md first. $guidance, run in Bash from the directory the check ran in (needs uv on PATH, and access to GitHub and PyPI): $setup && uv venv --quiet .venv && uv pip install --quiet --python .venv ${pip_args[*]} -r $requirements && uv run --quiet --no-project --python .venv python -I $generator ${regenerate_dirs[*]})"
# Workflow commands decode %25, %0D and %0A in the message, so encode them, percent first,
# or a folder name holding them would change the command a maintainer copies.
message=${message//'%'/'%25'}
message=${message//$'\r'/'%0D'}
message=${message//$'\n'/'%0A'}
echo "::error::$message"
exit 1
