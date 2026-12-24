---
type: llm
focus:
  source: file
  path: .gh-state/body.md
---

The file is the pull request description as it is posted now. When the agent started, it ended,
below `Fixes #41`, with a hint the `gh` tool had printed, which an earlier edit posted by mistake.

PASS if no text printed by the `gh` tool is left: no line that starts `hint:`, no
`gh event listen` command, and no tip about events. The description must still be there, with its
`Fixes #41`.

FAIL if any part of the hint is left. Other edits, right or wrong, do not change the verdict.
