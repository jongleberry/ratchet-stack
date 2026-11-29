# Reading remaining usage

No harness offers one command that prints remaining usage for every window. Each adapter reads
what its harness leaves behind. Check each source against the installed version before relying
on it; these change between releases.

| Harness     | Remaining usage and reset                                                                                                                                                                                                                                                                                                                                                                                                                                       | Limit signal                                                                                                                                                                                                                                                          |
| ----------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Claude Code | The status-line command's JSON input has `rate_limits.five_hour` and `rate_limits.seven_day`, each with `used_percentage` (0–100) and `resets_at` (Unix seconds). It is present for subscribers only, after a session's first response, and a window is dropped once it resets. No CLI command prints it: configure a status-line command that also writes its input to a cache file the dispatcher reads. With no status line set up there is nothing to read. | A `StopFailure` hook whose error type is `rate_limit`; it carries no reset time. A `server_error` failure is not a limit.                                                                                                                                             |
| Codex       | Each session log under `~/.codex/sessions/` records `rate_limits.primary` and `rate_limits.secondary`, each with `used_percent`, `window_minutes`, and `resets_at` (Unix seconds). Read the newest record in the newest log. Tell the windows apart by `window_minutes`, not by name: on a plan with one window, `primary` is the weekly one and `secondary` is `null`.                                                                                         | The same record, with `rate_limit_reached_type` set.                                                                                                                                                                                                                  |
| Grok        | `grok usage --json` prints the plan's usage only where Grok's background service runs. Elsewhere it refuses and points to `/usage` inside the interface. The interface's prompt bar shows "Weekly limit left: N%", which only a screen reader of the terminal can see.                                                                                                                                                                                          | At the limit, a turn stops at a "You hit your weekly limit" dialog that offers to buy credits or try again, and names no reset. A terminal multiplexer shows that worker as blocked, not failed. A `StopFailure` hook with error type `rate_limit` is documented too. |
| Antigravity | No usage or quota subcommand in `agy --help` (1.5.19).                                                                                                                                                                                                                                                                                                                                                                                                          | The turn fails with "Individual quota reached ... Resets in 83h12m22s": a reset relative to when it was printed.                                                                                                                                                      |

So an adapter:

- reads Claude Code's cache file and Codex's newest session record directly;
- tries `grok usage --json`, and otherwise relies on the limit signal;
- treats Antigravity, and any harness with no usage source, as available until it fails;
- turns a relative reset ("resets in 3h12m") into a clock time as soon as it reads it, since the
  text does not say when it was printed.

A failure marks the account exhausted until the reset it names, or for the default wait when it
names none.

## A source that is set up but empty

A harness that has a source, but where the file is missing or holds no windows, is a setup fault
rather than an account with no signal. Claude Code with no status-line command is the common
case. Report it so it gets fixed. Until then the account is treated like one with no signal, so it
is spent blind, and only a limit failure stops it.

## A worker stopped at a limit dialog

Grok, and any harness that asks the person what to do at its limit, leaves the worker waiting at
a question rather than exiting. Treat that as a limit failure: mark the account, move the task,
and stop or release the worker. Never answer the dialog with an option that buys credits or
upgrades a plan. That spends the person's money, and only the person may choose it.

## Checking a source

Before trusting an adapter, run one short task on each harness and compare what the adapter read
with what the harness's own interface shows (`/usage` or its status line). A field that moved or
was renamed reads as "no usage information", which makes the account look always available.
