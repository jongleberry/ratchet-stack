# Kinds of friction

Read the section for the kind you are journaling. Each says when it counts, what to capture beyond
the evidence every entry carries, and the fixes worth recommending. Name the kind in the entry's
`friction` field as a prefix, such as `ci-failure:lockfile-drift`.

## ci-failure

**Counts:** a failing CI run you had to look into, including one your own mistake caused; the
pattern across runs is what someone can fix. Not a run cancelled because a newer push replaced it.

**Capture:** the check or job, the run, and the commit; the first error line verbatim and the step
that printed it; whether a rerun with no change passed (a flake) or failed the same way; the cause,
or "unknown". When a third-party service was down, name it and check its status page if you can.

**Fixes:** a hook or local lint or test step that would have caught it before the push; a line in
`AGENTS.md` for the rule CI enforced; for a flake, the test or step to stabilize and what it
depends on (time, network, order); for an outage, usually nothing in the repository; say so. When
the failing check is a test whose error hides the cause, also capture what `unclear-failure` asks
for, in the same entry.

## unclear-failure

**Counts:** an assertion with no message, a bare "expected X, received Y", a stack trace that ends
in library code; a swallowed or rethrown error that lost the original; a test that fails only in
CI, on one platform, sometimes, or in some orders; a cause you had to bisect, log, or dig for. Not a
test you just wrote failing red before green, or a failure whose message told you the fix.

**Capture:** the test name and file, the command, the first error line; what you tried and ruled
out ("not the time zone: fails with UTC too"); the cause once known, or a labeled guess until then.
Journal as soon as you have the evidence, and append a follow-up that names the real cause later.
A verified cause that would mislead the next agent is also a learning.

**Fixes:** an assertion message or a more specific matcher; a log line, a clearer error, or the
original error kept in the code under test; a fixed clock, seed, port, or order; a doc line for a
setup step the test assumed.

## dev-setup

**Counts:** the repository's own instructions did not work on the first try: a documented command
failed, a step was missing, an env var, service, or tool no doc mentions, a version that had to
differ, or source or CI config you had to read to start the project. Not a setup that worked as
documented, even when slow. A sandbox or harness denial is `tool-friction`.

**Capture:** the command, the first error line, and the doc and section you followed; the versions
involved; what got it running, as exact commands, and whether you changed the repository or only
worked around it.

**Fixes:** the missing or wrong doc step, by section; an example env file, a service definition, or
a setup script step; a version pin or an early check with a clear message.

## tool-friction

**Counts:** a tool call, MCP server, or CLI failed and you retried, switched tools, or ran it
another way; a sandbox, permission, or policy denied a command the task needed; an error message
named the wrong cause; a command hung, timed out, or hit a rate limit; a usage limit or quota ran
out and changed your plan; a third-party service was down. Not your own typo fixed on the next try,
or a permission prompt the repository's docs say to expect.

**Capture:** the tool or command, the first error line, and the exit code or status; the
workaround as the exact command, and whether it is safe to reuse; a denied path or variable by name
only, never its contents or value.

**Fixes:** the tool's error message when it named the wrong cause; a permission or sandbox rule, or
an `AGENTS.md` note on how to run the command; a retry, timeout, or fallback in the calling script;
for a quota, how work is scheduled.

## slow-loop

**Counts:** a command you needed was slow enough that you stopped to wait; you ran a narrower one or
skipped it because the full one was too slow; a CI job spent most of its time on setup. Not a run
slow once because the machine was busy, or a wait for a person.

**Capture:** the command or job, how long it took (measured, not guessed), where the time went (the
slowest step, test file, or install), and what you ran instead and how long that took.

**Fixes:** a focused command written down in `AGENTS.md`; a cache for an install or download; a job
split to run in parallel; the slow test to speed up or move out of the default run, by file.

## correction

**Counts:** the user says you did something wrong, asks you to undo it, or tells you how they want
it instead; a reviewer, bot, or test finds a valid bug you introduced; you retract something you
told the user. Not a preference stated before you started, or a finding you reject with a reason
(that is `review-churn`). Journal right after you accept it, before you redo the work.

**Capture:** the correction in a few words and what you had done, with file and line or commit; the
assumption and where it came from (a habit, a doc, a similar file, nothing). Be specific and do not
apologize. Nothing about the user beyond the correction.

**Fixes:** the `AGENTS.md` rule, lint rule, test, or doc fix that would have stopped it. When the
rule is one the user would not want written down, say so and leave it out.

## ambiguity

**Counts:** a function, flag, or field with two plausible meanings that nothing settles; a doc,
comment, `AGENTS.md` rule, or issue that the code contradicts; two parts of the code that do the
same thing differently; a skill or rule that the user's direction contradicts (name the file). Not
a question one more file answered. Journal when you make the choice, not at the end.

**Capture:** each source and what it says, with file and line ("README Retries says 3 attempts;
`src/retry.ts:14` sets `MAX_RETRIES = 5`"); the readings, the one you acted on, and why; which
source is out of date, when the history shows it.

**Fixes:** fix the stale doc or comment, rename the thing, pin the behavior with a test, or add an
`AGENTS.md` rule. Choosing a reading is not a reason to stop: act on the safer one, or ask first
when the readings lead to changes that are hard to undo.

## asked-human

**Counts:** you asked the user, a reviewer, or an operator about the project (a convention, a
command, a permission, a priority, a term), or held back an action because you could not tell
whether it was allowed. Not a question about the user's preferences for this task, or a decision
only they can make. Journal once you have the answer.

**Capture:** the question, what you looked for and did not find, and the answer, in the user's
words if it is short.

**Fixes:** where the answer should live so the question never comes up again: an `AGENTS.md` rule,
a doc section, a skill, a comment, or a check. Name the file.

## abandoned-approach

**Counts:** you reverted a change because it did not work, closed a change request unmerged,
dropped a plan after starting it, or handed the task back or to another agent because you could not
finish. Not an approach rejected on paper, unless the reason is not obvious.

**Capture:** the approach in a sentence and what it changed (branch, commit, change request); why it
failed, with evidence; for a handoff, what you were given, what you would have needed, and what you
tried.

**Fixes:** a note where the next attempt will see it: the issue, the change request, or a comment at
the code that tempted the approach; for a handoff, what the brief should have included.

## review-churn

**Counts:** a change request took more review rounds than the project's norm, or several rounds
caught the same kind of problem; a reviewer found something you had been told to avoid; a finding
was wrong and you rejected it with a reason. Journal when the change request merges or when you
reject the finding.

**Capture:** the change request, the number of rounds, and what each caught, grouped by kind; for a
wrong finding, the finding, the reviewer, and the evidence that it was wrong.

**Fixes:** a lint rule, test helper, or check for the recurring kind; a rule in `AGENTS.md` or a
skill when it cannot be checked; for a wrong finding, the reviewer's configuration or context.

## lost-context

**Counts:** after a handoff, a compaction, or picking up another agent's branch, you reread code,
logs, or history to learn what was already done or decided; you redid work or repeated a failed
approach because nothing said so. Not reading you would have done anyway. One entry for what was
missing, not one per thing you reread.

**Capture:** what was missing and how you rebuilt it; roughly how long it took and what you redid;
references to the earlier session, change request, or issue.

**Fixes:** the handoff note or change-request description that should have held it; the earlier
entry that should have been written; an `AGENTS.md` rule for what a handoff includes.

## roundtrips

**Counts:** you polled something until it changed; made one call per item where one call could
cover them all; read a file or log in many pieces; retried a failing call or tried flags until one
worked; a task the user sees as one step took more than about ten tool calls. Not calls that each
did different, necessary work. One entry per workflow, written when it is done.

**Capture:** the workflow in a sentence; roughly how many calls or turns, which repeated, and what
each waited on, with cost or tokens if the harness shows them; the tools by name.

**Fixes:** name the one tool that would replace the loop and where it would live: a command that
waits for a state change, a batch form of the call, an output option that returns everything at
once, a script, CLI subcommand, or MCP tool for the whole workflow, or a line in `AGENTS.md` naming
a tool that exists but was hard to find.
