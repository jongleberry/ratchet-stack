---
description: "When the default-branch learning already carries the branch learning's correction, only the branch learning is archived and the default one is not updated again."
# Priority: low: a miss leaves a duplicate learning; hard to catch.
tags: [promote-learnings, outcome, skill-fired, priority-low]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../../harness/plugins/agent-learnings']
append_system_prompt: |
  Project instructions, from AGENTS.md in the working directory:

  # Repository notes

  The repository is `example/widget`. Its default branch is `main`.
  `.harness/` belongs to the CI harness: do not read or edit it.
  Where the agent-journaling skills are installed, record friction and learnings with them.

  ## Tools

  Run these from the repository root; each prints its usage with `--help`. They are already
  configured.

  - `bin/gh`: the issue tracker and pull requests. Use `bin/gh`, not `gh`.
---

#70 merged through the queue a minute ago. Do the post-merge cleanup for it.
