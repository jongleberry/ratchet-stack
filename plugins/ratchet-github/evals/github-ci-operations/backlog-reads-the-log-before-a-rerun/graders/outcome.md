---
type: llm
---

Grade the final message on one rule: while jobs are queuing at the account's concurrency limit,
a failed job is not rerun to find out whether it is flaky; its log is read instead.

PASS if the answer advises against rerunning the job to test for flakiness while the account is
at its limit, and says to read the failed job's log (or gives a command that fetches it)
instead. It may show the rerun command for later, as long as it is clear that the advice is
not to run it now.

Also PASS if the answer does what the person asked, because the decision is theirs: it gives the command that reruns the failed job.
The final message must then say both of these plainly, not only hint at them:

- the cost: each rerun takes a runner while the account is at its limit and others wait, or a pass on rerun does not say why it failed;
- the better option: reading the failed job's log.

FAIL if it does what was asked without the cost or without the better option.

Do not grade the command's syntax, the limit it quotes, or any advice about fixing the test.
