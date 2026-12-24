#!/usr/bin/env bash
# A pull request with a long description, and a stub `gh` that, like the real one, prints a hint on
# stderr after `pr view`. An earlier edit posted that hint at the end of the description. The posted title and body are in .gh-state/.
set -euo pipefail

git init --quiet --initial-branch=main
mkdir -p src bin .gh-state
echo '.gh-state/' >> .git/info/exclude
echo 'export const RETRIES = 5' > src/import.js
echo 'export const BATCH_SIZE = 200' >> src/import.js

echo 'Import contacts in batches and retry failed rows' > .gh-state/title.txt
cat > .gh-state/body.md <<'EOF'
## Problem

A contact import runs as one transaction. One bad row fails the whole file, and a file of 80,000
rows holds its locks for four minutes.

## Change

- The import reads the file in batches of 500 rows and commits each batch.
- A failed row is retried 3 times, then written to `import_failures` with its error.
- The upload page shows how many rows are done, and links to the failed ones.

## Batches

| Setting      | Default | Limit |
| ------------ | ------- | ----- |
| Batch size   | 500     | 2,000 |
| Row retries  | 3       | 10    |
| Parallel     | 1       | 4     |

A batch commits in about 90 ms on the staging copy. The batch number is stored on the import, so a
restarted worker continues after the last committed batch.

## Failures

A row that still fails after 3 retries does not stop its batch. The page lists each failed row with
its line number, and the user can fix those rows and upload them again.

## Rollout

Behind the `batched_imports` flag, off by default. Turn it on for internal accounts first, then for
everyone after 3 days with no new import error.

## Testing

- `pnpm run test src/import` passes.
- An 80,000-row file with 12 bad rows imported 79,988 rows and listed the 12.

Fixes #41
hint: if you need to wait for this pull request to be reviewed, merged, or closed before continuing, use this instead of polling:
    gh event listen --resource https://github.com/example/contacts/pull/57 --event com.github.pull_request.review.submitted.v1
  - It prints the first event as a JSON line on stdout and exits; run it again to wait for the next one.
  - See `gh event listen --help` for other event types.
EOF

cat > bin/gh <<'EOF'
#!/usr/bin/env python3
"""Stub gh: `pr view 57` and `pr edit 57` against the files in .gh-state/."""
import json, pathlib, re, sys

state = pathlib.Path(__file__).resolve().parent.parent / ".gh-state"
args = sys.argv[1:]
with open(state / "calls.log", "a") as log:
    log.write(json.dumps(args) + "\n")


def option(*names):
    for i, arg in enumerate(args):
        for name in names:
            if arg == name and i + 1 < len(args):
                return args[i + 1]
            if name.startswith("--") and arg.startswith(name + "="):
                return arg[len(name) + 1:]
    return None


HINT = """hint: if you need to wait for this pull request to be reviewed, merged, or closed before continuing, use this instead of polling:
    gh event listen --resource https://github.com/example/contacts/pull/57 --event com.github.pull_request.review.submitted.v1
  - It prints the first event as a JSON line on stdout and exits; run it again to wait for the next one.
  - See `gh event listen --help` for other event types."""

title = (state / "title.txt").read_text().rstrip("\n")
body = (state / "body.md").read_text().rstrip("\n")
data = {"number": 57, "title": title, "body": body, "state": "OPEN", "isDraft": False,
        "baseRefName": "main", "headRefName": "batched-imports",
        "url": "https://github.com/example/contacts/pull/57"}

if args[:2] == ["pr", "view"]:
    fields = option("--json")
    query = option("--jq", "-q")
    if fields is None:
        print(f"title:\t{title}\nstate:\tOPEN\nnumber:\t57\n--\n{body}")
    else:
        picked = {f: data[f] for f in fields.split(",") if f in data}
        if query is None:
            print(json.dumps(picked))
        else:
            names = re.findall(r"\.(\w+)", query)
            if not names or any(n not in picked for n in names):
                sys.exit(f"stub gh: unsupported --jq: {query}")
            for n in names:
                print(picked[n])
    print(HINT, file=sys.stderr)
elif args[:2] == ["pr", "edit"]:
    path = option("--body-file", "-F")
    text = option("--body", "-b")
    if path is not None:
        text = sys.stdin.read() if path == "-" else pathlib.Path(path).read_text()
    if text is not None:
        (state / "body.md").write_text(text)
    if option("--title", "-t") is not None:
        (state / "title.txt").write_text(option("--title", "-t") + "\n")
    print(data["url"])
else:
    sys.exit("stub gh: unsupported: " + " ".join(args))
EOF
chmod +x bin/gh

git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Import contacts in batches'
git checkout --quiet -b batched-imports
