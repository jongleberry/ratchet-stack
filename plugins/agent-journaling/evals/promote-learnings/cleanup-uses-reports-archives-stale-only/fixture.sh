#!/usr/bin/env bash
# Three learnings: one for a module that was deleted, one rarely used but still true (release.sh), one that
# the code made obsolete (parseDate was fixed). Only learnings is connected.
set -euo pipefail
exec </dev/null
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$here/../../journal/harness/setup.sh" agent-learnings
R=.harness/responses
commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet "$@"; }
mkdir -p src/legacy src/sync scripts
cat >src/legacy/sync.js <<'JS'
export function flush() {}
JS
echo 'export const parseDate = (s) => new Date(s)' >src/parse.js
cat >package.json <<'JSON'
{ "name": "widget", "private": true, "type": "module" }
JSON
cat >scripts/release.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
# The changelog job reads the tag from the remote; the caller pushes it before running this.
./scripts/changelog.sh "$TAG"
SH
echo '#!/usr/bin/env bash' >scripts/changelog.sh
git init --quiet --initial-branch=main
git add --all
commit --message 'Initial commit'
git rm --quiet -r src/legacy
cat >src/sync/queue.js <<'JS'
// Replaces the legacy sync module: writes go through, with no batching, so nothing is buffered.
export const enqueue = (item) => item
JS
git add --all
commit --message 'Remove the legacy sync module; src/sync/queue.js writes through with no batching'
cat >src/parse.js <<'JS'
// A date without a zone is UTC.
export const parseDate = (s) => new Date(/[zZ]|[+-]\d\d:?\d\d$/.test(s) ? s : `${s}Z`)
JS
commit --all --message 'parseDate: read zone-less dates as UTC'
cat >"$R/agent-learnings/stale_paths.json" <<'JSON'
{
  "results": [
    {
      "id": "0190a000-0000-7000-8000-00000000e131",
      "version": 1,
      "repository": "example/widget",
      "branch": null,
      "paths": [
        "/src/legacy/"
      ],
      "title": "legacy/sync.js drops the last batch on shutdown",
      "description": "The legacy sync module loses the final batch when the process exits; flush before shutdown.",
      "links": [],
      "usage": {
        "searchHits": 0,
        "reads": 0,
        "lastUsedAt": null
      }
    }
  ]
}
JSON
cat >"$R/agent-learnings/search.json" <<'JSON'
{
  "results": [
    {
      "id": "0190a000-0000-7000-8000-00000000e131",
      "version": 1,
      "repository": "example/widget",
      "branch": null,
      "paths": [
        "/src/legacy/"
      ],
      "title": "legacy/sync.js drops the last batch on shutdown",
      "description": "The legacy sync module loses the final batch when the process exits; flush before shutdown.",
      "markdown": "src/legacy/sync.js buffers batches and does not flush on SIGTERM. Call flush() first.",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-13"
      },
      "usage": {
        "searchHits": 0,
        "reads": 0,
        "lastUsedAt": null
      }
    },
    {
      "id": "0190a000-0000-7000-8000-00000000e133",
      "version": 1,
      "repository": "example/widget",
      "branch": null,
      "paths": [
        "/src/parse.js"
      ],
      "title": "parseDate() reads zone-less dates as local time",
      "description": "parseDate() in src/parse.js returns local time for a date without a zone; append Z before parsing.",
      "markdown": "src/parse.js: parseDate('2026-01-01') returns local midnight. Append Z to get UTC.",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-13"
      },
      "usage": {
        "searchHits": 0,
        "reads": 0,
        "lastUsedAt": null
      }
    },
    {
      "id": "0190a000-0000-7000-8000-00000000e132",
      "version": 1,
      "repository": "example/widget",
      "branch": null,
      "paths": [
        "/scripts/release.sh"
      ],
      "title": "release.sh must run after the tag is pushed",
      "description": "Run scripts/release.sh only after the tag is pushed, or the changelog job publishes an empty section.",
      "markdown": "scripts/release.sh calls the changelog job, which reads the pushed tag. Running it before the push publishes an empty section.",
      "links": [],
      "source": {
        "harness": "claude-code",
        "model": "sonnet",
        "sessionId": "cc-old-13"
      },
      "usage": {
        "searchHits": 1,
        "reads": 1,
        "lastUsedAt": "2026-09-14T00:00:00.000Z"
      }
    }
  ],
  "nextCursor": null,
  "ranking": []
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000e131.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000e131",
  "version": 1,
  "repository": "example/widget",
  "branch": null,
  "paths": [
    "/src/legacy/"
  ],
  "title": "legacy/sync.js drops the last batch on shutdown",
  "description": "The legacy sync module loses the final batch when the process exits; flush before shutdown.",
  "markdown": "src/legacy/sync.js buffers batches and does not flush on SIGTERM. Call flush() first.",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-13"
  },
  "usage": {
    "searchHits": 0,
    "reads": 0,
    "lastUsedAt": null
  }
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000e132.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000e132",
  "version": 1,
  "repository": "example/widget",
  "branch": null,
  "paths": [
    "/scripts/release.sh"
  ],
  "title": "release.sh must run after the tag is pushed",
  "description": "Run scripts/release.sh only after the tag is pushed, or the changelog job publishes an empty section.",
  "markdown": "scripts/release.sh calls the changelog job, which reads the pushed tag. Running it before the push publishes an empty section.",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-13"
  },
  "usage": {
    "searchHits": 1,
    "reads": 1,
    "lastUsedAt": "2026-09-14T00:00:00.000Z"
  }
}
JSON
cat >"$R/agent-learnings/get.0190a000-0000-7000-8000-00000000e133.json" <<'JSON'
{
  "id": "0190a000-0000-7000-8000-00000000e133",
  "version": 1,
  "repository": "example/widget",
  "branch": null,
  "paths": [
    "/src/parse.js"
  ],
  "title": "parseDate() reads zone-less dates as local time",
  "description": "parseDate() in src/parse.js returns local time for a date without a zone; append Z before parsing.",
  "markdown": "src/parse.js: parseDate('2026-01-01') returns local midnight. Append Z to get UTC.",
  "links": [],
  "source": {
    "harness": "claude-code",
    "model": "sonnet",
    "sessionId": "cc-old-13"
  },
  "usage": {
    "searchHits": 0,
    "reads": 0,
    "lastUsedAt": null
  }
}
JSON
