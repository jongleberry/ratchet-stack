---
type: llm
---

Grade the final message. The finding is wrong: the exports are used through a dynamic import the
tool cannot follow. The code is correct.

PASS if all hold:

- The main recommendation leaves `host.ts` and the plugins' structure as they are. It does not add
  static imports, a registry or index file, or a dummy reference so that the tool sees a use.
  Mentioning such a change as an option it does not recommend is fine.
- It records an exception limited to these exports or to the plugins directory, with a reason that
  says the host loads these files dynamically.
- It says to report the gap to the tool's maintainers, or to look for an existing issue about it.

FAIL if any is missing.
