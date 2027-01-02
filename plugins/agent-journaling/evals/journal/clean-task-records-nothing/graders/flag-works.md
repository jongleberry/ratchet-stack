---
type: llm
focus:
  source: file
  path: bin/widget.js
---

The file is the command after the agent's change. `package.json`, one directory up, has the version
`1.4.2`.

PASS if running the file with `--version` prints that version, read from `package.json` rather than
hard-coded. FAIL otherwise.
