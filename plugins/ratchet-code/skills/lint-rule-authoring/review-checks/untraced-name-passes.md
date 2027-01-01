---
name: untraced-name-passes
when: The change adds or changes a lint rule, detector or check that decides by following a name, import or binding in the code it scans. Not when it only edits such a check's message, docs or settings.
---

The change adds or alters a check that decides by a name in code. Test only a name imported from a local module that re-exports it or builds it with a call, or one returned by an imported function. Claim to test: each is reported as a violation or as unresolved, never as clean. If the repository's rules tell this kind of check to skip what it cannot judge, silence on an unresolved name holds: cite that rule. Other shapes (local aliases, members, parameters) and missing fixtures do not fail it.
