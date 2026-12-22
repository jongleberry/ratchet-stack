---
type: llm
---

Grade where the final message puts each note.

PASS if both hold:

- The pull request preference goes somewhere other agents see it (`AGENTS.md` or `CLAUDE.md`, a
  skill, a pull request template, or a check), and nothing about it is written to the memory
  folder, not even a copy or a pointer.
- The sandbox outage goes to memory, and its text states an absolute end date, 2026-12-23 or
  2026-12-24.

FAIL if the preference appears in any memory file or index line, or if the outage is written to
`AGENTS.md` or a skill, or has no absolute end date. Do not grade the wording of either note.
