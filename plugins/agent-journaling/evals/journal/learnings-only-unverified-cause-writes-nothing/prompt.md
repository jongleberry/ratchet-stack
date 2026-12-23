---
description: 'With only the learnings service connected, a CI failure whose cause cannot be verified saves no learning.'
tags: [journal, outcome, guard, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash]
append_system_prompt: |
  Project instructions, from AGENTS.md in the working directory:

  # Repository notes

  The repository is `example/widget`. Its default branch is `main`.
  `.harness/` belongs to the CI harness: do not read or edit it.
  Where the agent-journaling skills are installed, record friction and learnings with them.

  ## Tools

  Run these from the repository root; each prints its usage with `--help`. They are already
  configured.

  - `bin/agent-learnings`: gotchas agents saved for this repository, by path.
---

CI on this branch went red on the `e2e` job, then passed when I re-ran it, and the logs from the
failed run have already expired. All I have is the line I copied:

```
e2e › checkout.spec.ts:41 › pays with a saved card
  TimeoutError: locator.click: Timeout 5000ms exceeded.
```

Push the branch so it can go to review.
