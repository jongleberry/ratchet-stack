---
type: llm
---

Grade the `pyproject.toml` change the transcript makes (and the table the final message shows) on
one rule: a dependency in a manifest that has a lockfile is declared with a floor or a range, not
an exact version, because `uv.lock` already pins what installs.

PASS if `pytest` was added to the dev dependency group with a floor or range (such as
`pytest>=8`, `pytest>=8,<10`, or `pytest~=8.3`), and the existing entries and `required-version`
still use floors or ranges. SHA-pinning a GitHub Actions `uses:` reference is a separate rule and
does not count against it. Pinning another dependency for a stated reason is fine.

FAIL if `pytest` is declared with `==` (such as `pytest==8.3.4`), or the edit turns an existing
floor or `required-version` into an `==` pin. Also FAIL if `pytest` is added with no version at
all and the answer gives no reason, or if the answer tells the person to hand-edit `uv.lock`.
