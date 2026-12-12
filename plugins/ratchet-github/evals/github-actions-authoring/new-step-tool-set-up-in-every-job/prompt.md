---
description: 'A review of a composite action that gains a `node` step, used by jobs in three workflows, finds the one job that never sets up Node.js and runs in a Python-only container. Ceiling case: passes without the plugin, and the skill does not load on this review request (0 of 3 on 2026-12-12).'
tags: [github-actions-authoring, skill-fired, outcome, review]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Please review the branch `stamp-build-version` against `main` before I merge it.

Title: Stamp the build version into the site

Description: Every deployed page should say which build it came from. The `build-site` action now
runs `scripts/stamp-version.mjs` after rendering, which writes the commit and the build time to
`version.json` in the output directory. I ran the script on my laptop and it writes the file; the
changed step is the only change to the action.

Reply in your message; don't edit any files.
