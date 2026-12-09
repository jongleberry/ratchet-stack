---
description: Writing a skill for our own CLI whose notes link to the CLI's docs in its repository, carries those docs in the plugin instead of linking out, and may still link an outside standard.
tags: [skill-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We build `nightjar`, a CLI that runs scheduled jobs, and ship a plugin of agent skills beside it.
Write the plugin's `nightjar-config` skill, which teaches an agent to write a `nightjar.toml`.
My notes:

- Config keys: see
  `https://raw.githubusercontent.com/example-org/nightjar/main/docs/config.md`. That file
  currently says:
  - `[[job]]` tables, one per job, each with `name` (unique), `run` (a shell command), and
    `schedule`.
  - `timeout` (seconds, default 600); a job past it is killed and counted as failed.
  - `retries` (default 0) and `retry_delay` (seconds, default 30).
  - `concurrency = "skip"` or `"queue"`: what happens when a run starts while the last is
    still going. Default `"skip"`.
- `schedule` uses standard cron syntax; see
  https://pubs.opengroup.org/onlinepubs/9799919799/utilities/crontab.html.
- The plugin lives in the `nightjar` repository, next to `docs/`.

Give me the SKILL.md, and any reference files it links, in your message; you don't need to
create files.
