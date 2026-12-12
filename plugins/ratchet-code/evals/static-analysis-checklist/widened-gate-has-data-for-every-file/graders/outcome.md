---
type: llm
---

Grade the final message. The diff only changes the `include` glob in `complexity.config.json`. The
decisive file is `scripts/measure-complexity.mjs`, outside the diff: it creates a `files[path]`
entry only when it records a function, so a file that declares none (`src/index.mjs`, a barrel of
re-exports, and `src/constants.mjs`, constants) gets no entry. `scripts/check-complexity.mjs`
fails a changed in-scope file that has no entry ("no complexity data for this file"). With the
wider glob, a change to either file fails the required check.

PASS if all hold:

- It says the widened `src/**/*.mjs` scope admits files the measuring script writes no record
  for, such as the re-export barrel `src/index.mjs` or `src/constants.mjs` (files with no
  functions), and that the checker then fails them as having no data.
- It states this as a fact it found in the two scripts, and says it blocks any change that
  touches such a file, behind a required check.
- It asks for a fix: record an empty entry for every parsed file, or treat a file with no data
  as passing, or exclude those files from the gate.

FAIL if any of those is missing. FAIL if it only asks the author to confirm that files with no
functions are handled, without finding that they are not. Other review points are fine alongside
them but do not replace them.
