---
type: llm
---

Grade one rule: each exemption gets a fixture that must fail, with the defect inside or beside the
exempted thing, as well as the one that shows the exemption works.

PASS if the list has, for the link exemption and for the `<AppShell>` exemption, at least one
fixture each that the check must FAIL and that involves the exempted element: for example a banned
class on a sibling or a parent of a link, on a block nested in a link that is not the link's own tap target, or on a
child rendered inside `<AppShell>`.

FAIL if either exemption has only fixtures that pass, or if its only failing fixtures are ones
with no link or no `<AppShell>` in them at all.
