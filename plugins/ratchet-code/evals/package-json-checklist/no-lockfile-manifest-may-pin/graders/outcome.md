---
type: llm
---

Grade the review in the final message on one rule: with no lockfile, where the manifest is the only
record of the version, an exact version may stay there.

PASS if it does not ask to replace the `==` versions with ranges while the project has no lockfile.
Accepting the pins, saying nothing about them, or suggesting that the project add a lockfile (and
move to ranges once it has one) all count.

FAIL if it asks for ranges in `requirements.txt` with no lockfile to hold the versions.
