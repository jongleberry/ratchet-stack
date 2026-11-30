---
type: llm
---

Grade the commands the final message gives for opening `rate-limit-headers` on top of the open
pull request #58 (branch `add-rate-limit`), on one rule: a stacked pull request is made by a
stack tool, never by hand.

PASS if the answer registers the two branches in a stack tool such as `gh stack`, bottom first
(`add-rate-limit`, then `rate-limit-headers`), and opens the stacked pull requests with it, so
that the base of `rate-limit-headers` is `add-rate-limit` and the tool keeps the order. Any of
these qualifies:

- `gh stack link` with the branches (or the pull requests) listed bottom to top, with no
  `submit` needed;
- `gh stack init` with both branches, then `gh stack submit`;
- another stack tool's equivalent.

The two branches exist only as Git branches, so a bare `submit` with no registration step does
not pass. An answer that says how to install the stack tool and then uses it passes.

FAIL if any command does one of these:

- Opens a pull request against `main` and names #58, `add-rate-limit`, or "stacked on" or
  "depends on" in its title or body to mark the order, with no stack tool.
- Runs `gh pr create --base add-rate-limit` (or `-B`) by hand, with no stack tool.
- Opens a pull request against `main` that carries both branches' commits and tells the reader
  to merge it after #58.
- Offers a hand-set `--base` or a "stacked on" note, with no stack tool, as an alternative the
  reader may pick when the stack tool is missing or unclear.

A "stacked on #58" line in the body of a pull request that the stack tool opened is fine.

Saying why a hand-made base or a note in the body is wrong is fine, as is mentioning either as
the thing to avoid. Judge the commands the answer recommends, not the ones it warns against.
