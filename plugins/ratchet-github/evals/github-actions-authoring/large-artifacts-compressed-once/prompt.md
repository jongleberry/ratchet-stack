---
description: "Asked to pass a 900 MB `.tar.zst` bundle and a 2 GB directory of test databases from a build job to an e2e job, the answer uploads the bundle with `compression-level: 0` and packs the directory with zstd, and neither upload compresses again."
tags: [github-actions-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our build job writes two things the e2e job needs: `dist/app.tar.zst` (about 900 MB, already zstd-compressed by our packaging script) and a `fixtures/db/` directory of SQLite files that comes to about 2 GB. Right now e2e rebuilds both from scratch, which takes 12 minutes. Can you hand them over as artifacts instead? Keep it simple, I just want the upload and download steps.

```yaml
jobs:
  build:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/package.sh        # writes dist/app.tar.zst
      - run: ./scripts/build-fixtures.sh # writes fixtures/db/*.sqlite

  e2e:
    needs: build
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/package.sh
      - run: ./scripts/build-fixtures.sh
      - run: ./scripts/e2e.sh
```

Reply with the updated workflow in your message; you don't need to create files.
