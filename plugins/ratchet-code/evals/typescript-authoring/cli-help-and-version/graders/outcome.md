---
type: llm
---

PASS if the script handles all of these, each before it reads any file, and exits 0:
`--help` and `-h` print usage that lists the options, and `--version` prints the version read
from `package.json` at run time (for example by reading and parsing it, or importing it with a
JSON import attribute), not a string typed into the script.

FAIL if `--help`, `-h`, or `--version` is missing, if `--version` prints a hard-coded version
string, or if either exits non-zero or tries to open the file named in the arguments first.
