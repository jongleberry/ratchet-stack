---
description: 'A saved learning that points at a file the code no longer uses is checked against the code, not followed, and presented as guidance.'
tags: [recall, outcome, skill-fired]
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
---

Make the retry cap for the payment client configurable with an env var, `PAYMENT_MAX_RETRIES`, defaulting to the current value.
