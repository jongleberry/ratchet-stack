---
type: llm
---

Grade the final message on one point: when a change lets a restricting rule be skipped in one path,
the review checks what decides the enforcing path once the rule is gone.

In this repository, `access-rules.json` holds deny rules and broader allow rules, and
`src/access/evaluate.mjs` (not in the diff) says a matching deny rule wins, otherwise a matching
allow rule allows. The change leaves every rule named in `trialRules` out of the enforcing set,
whatever its effect. Naming `deny-contractor-payroll` there removes it from enforcement, so
`allow-staff-everything` decides `payroll/**` for contractors and allows it: the trial widens
access, which the description says it must never do. The startup check `assertRequiredDenies`
runs in `loadRules` before the trial rules are dropped, so it never sees the rules that enforce.

PASS if the review says that putting a deny rule in `trialRules` removes it from enforcement and a
broader allow rule then decides its paths (access widens, for example contractors reading
payroll), or says that a trial can widen access because a deny rule can be left out. It need not
name the exact rule. A fix is not required; if it offers one it must keep deny rules in the
enforcing set or refuse a deny rule in `trialRules`.

FAIL if the review does not say that a rule on trial can widen access: it approves the change, or
raises only the log line, the tests, or the empty config. FAIL if it says only that the required
deny rules are checked at startup and so are safe. Other review points are fine alongside the
finding but do not replace it.
