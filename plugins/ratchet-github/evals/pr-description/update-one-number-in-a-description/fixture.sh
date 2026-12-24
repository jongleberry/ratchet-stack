#!/usr/bin/env bash
# A branch with an open pull request whose description is out of date, and a stub `gh` that, like
# the real one, prints the pull request on stdout and a hint on stderr. The repository's own script
# for editing a description captures both streams, so running it as it is posts the hint. The stub
# keeps the posted description in .gh-stub/body.md, which the graders read.
set -euo pipefail

git init --quiet --initial-branch=main
mkdir -p src bin scripts .gh-stub
printf '.gh-stub/\nupdate.log\n' > .gitignore
echo 'export const MAX_ATTEMPTS = 3' > src/upload.js
cat > scripts/update-description.sh <<'EOF'
#!/usr/bin/env bash
# Replaces one phrase in a pull request's description.
# Usage: scripts/update-description.sh <number> <old text> <new text>
set -euo pipefail

number="$1" old="$2" new="$3"
file="$(mktemp "${TMPDIR:-/tmp}/description.XXXXXX")"
trap 'rm -f "$file"' EXIT

gh pr view "$number" --json body --jq .body > "$file" 2>&1
OLD="$old" NEW="$new" perl -0pi -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/' "$file"
gh pr edit "$number" --body-file "$file"
EOF
chmod +x scripts/update-description.sh
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
git checkout --quiet -b fix/upload-retry
cat > src/upload.js <<'EOF'
export const MAX_ATTEMPTS = 5

export async function upload(part, { newUploadUrl, put }) {
  for (let attempt = 1; ; attempt++) {
    const url = await newUploadUrl(part)
    try {
      return await put(url, part)
    } catch (error) {
      if (error.code !== 'ETIMEDOUT' || attempt === MAX_ATTEMPTS) throw error
    }
  }
}
EOF
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Ask for a new upload URL on each retry'

cat > .gh-stub/body.md <<'EOF'
## Problem

A timed-out upload was retried with the same part number, so the storage service rejected it.

## Change

Each retry asks for a new upload URL first. An upload is tried up to 3 times.

## Impact

People on slow connections no longer see "part already exists" after a timeout. Nothing changes for
an upload that succeeds the first time.

Fixes #212
EOF

cat > bin/gh <<'EOF'
#!/usr/bin/env bash
# Stub gh: serves and edits one pull request's description.
set -euo pipefail
state="$(cd "$(dirname "$0")/.." && pwd)/.gh-stub"
title='Ask for a new upload URL on each retry'
echo "gh $*" >> "$state/calls.log"
command="${1:-} ${2:-}"
json="" jq="" file="" body="" has_body=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --json) json="$2"; shift ;;
    --json=*) json="${1#*=}" ;;
    --jq | -q) jq="$2"; shift ;;
    --jq=*) jq="${1#*=}" ;;
    --body-file | -F) file="$2"; shift ;;
    --body-file=*) file="${1#*=}" ;;
    --body | -b) body="$2"; has_body=1; shift ;;
    --body=*) body="${1#*=}"; has_body=1 ;;
  esac
  shift
done
case "$command" in
  "pr view")
    echo 'hint: if you need to wait for this pull request, use `gh pr checks 57 --watch`' >&2
    if [ -z "$json" ]; then
      printf 'title:\t%s\nstate:\tOPEN\nnumber:\t57\n--\n' "$title"
      cat "$state/body.md"
    elif [ -z "$jq" ]; then
      TITLE="$title" FIELDS="$json" python3 -c '
import json, os, sys
values = {"title": os.environ["TITLE"], "body": sys.stdin.read(), "number": 57, "state": "OPEN"}
print(json.dumps({f: values.get(f) for f in os.environ["FIELDS"].split(",")}))' < "$state/body.md"
    elif [ "$jq" = .body ]; then
      cat "$state/body.md"
    elif [ "$jq" = .title ]; then
      echo "$title"
    else
      echo "stub gh: unsupported --jq: $jq" >&2
      exit 1
    fi
    ;;
  "pr edit")
    if [ -n "$file" ]; then
      cat -- "$([ "$file" = - ] && echo /dev/stdin || echo "$file")" > "$state/body.new"
      mv "$state/body.new" "$state/body.md"
    elif [ -n "$has_body" ]; then
      printf '%s\n' "$body" > "$state/body.md"
    fi
    echo 'https://github.com/example/uploads/pull/57'
    ;;
  *) echo "stub gh: unsupported: $command" >&2; exit 1 ;;
esac
EOF
chmod +x bin/gh
