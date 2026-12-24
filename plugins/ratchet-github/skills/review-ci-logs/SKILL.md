---
name: review-ci-logs
description: You must load this before you answer or act when a CI run fails or flakes, when asked why a job or check failed or handed a failing log, when asked to make CI green or quieter, or to make a CI script or setup step survive an intermittent failure, add a retry, or silence output. Find the first cause the repository owns, and fix it without hiding diagnostics.
---

# Review CI logs

Read every applicable `AGENTS.md` first, then the CI docs. Repository-local policy overrides
these defaults. For CI that passes but is slow or queued, use `github-ci-operations`. For the
commands, read its [cookbook](../github-ci-operations/references/cookbook.md).

1. Pick the runs. For a run you were given, inspect only that run. Otherwise choose a few failed
   and a few successful runs inside a bounded window.
2. Fetch only the failed jobs' logs to a temporary directory and read the failed steps there.
   Do not download or stream the run's whole log archive. Remove the files afterwards.
3. Classify each finding: a real error, misleading output, a cascade from an earlier error, a
   diagnostic worth keeping, or volume only. Find the first cause the repository owns. Later errors
   are usually the cascade. When the log shows what failed but not why, read what that step reads
   in the repository, such as its configuration and the file it names, and say why. Do not hand
   back a list of possible reasons you could have checked.
   Then say what kind of failure it is, because each needs a different response:
   - **Caused by the change**: the failure follows the pull request's diff. Fix it there.
   - **Known flake**: the same test or job has both failed this way and passed on unchanged code,
     on other commits or in other attempts. A test that fails every time is broken, not flaky.
     Search for an issue that tracks it and cite it, or say that none was found; a second issue
     for one flake splits its history.
   - **Infrastructure**: a runner, network, cache, or registry failed, not the code. Say which.
   - **Outage**: the provider's status page or the same error across unrelated repositories
     shows a service down. Wait for it to recover; there is nothing to fix.
     Do not rerun a failed job to find out which it is. A rerun spends a runner and a pass proves
     nothing about the cause; read the log. Rerun only once the kind is known: a known flake you
     have cited, or an infrastructure or outage failure whose cause has passed.
4. Compare the failing job with what was run locally before the push: the same commit, project,
   target, fixtures, and configuration. Say which of these holds: the local check was skipped, it
   passed in a different scope or environment, the failure can only happen in CI, or it is
   unknown. The same command name does not prove the same scope. Do not call an outside
   infrastructure failure a gap in local checks.
5. When the cause is one the repository owns, make one bounded fix at the cause. For an outage,
   or an infrastructure failure outside the repository, report it and make no fix: the rest of
   this step and step 6 are for a failure the repository owns. Step 7 still applies. Keep
   non-zero exits, the primary error, artifacts, summaries, and diagnostic output. Do not hide
   stderr, quiet output globally, or add a retry that masks the cause. A retry is right only for
   the same idempotent operation failing for a transient outside reason.

   To quiet a noisy step, turn the noise off where it is made: a server's notice level, or a
   log level or reporter that still prints errors. Take out a flag that silences errors as well,
   such as `pnpm install --silent`, which prints nothing even when the install fails.

   A download in CI is that case: a tool, a package, or a test dependency fetched during setup.
   Retry it once, so two attempts in total, and give each attempt a short timeout, a small
   multiple of what a healthy download takes. Retry when the attempt timed out, the connection
   failed, the response was a 408 or a 429, or the file failed its checksum. On a
   checksum mismatch, delete the cached download before the second attempt, so the retry
   fetches it again instead of checking the same bad file. A mismatch is usually a truncated or
   corrupt transfer, and a fresh fetch fixes that. If the second download also mismatches,
   fail and print the expected digest and each attempt's actual one: tampering or a wrong
   pinned digest still fails loudly, and the log shows which. Never retry any other 4xx, which
   a second attempt repeats. A long timeout with several retries turns one stalled host into
   minutes on every shard. This does not allow retrying a test.

   When a person asks outright for a retry around a step whose cause the repository owns, add the
   retry and also fix the cause. Say what the retry costs, that it can hide a real failure such as
   an intermittent bug in a test, and name the better option: the fix alone, with no retry. When
   the step is not safe to run twice, such as a publish, a deploy, or a migration that can fail
   partway, also say that a second attempt can repeat what the first one did, and offer to make
   the step safe to rerun first.

6. Add a focused regression check, run the workflow checker, and compare the output before and
   after where that means something. Report what was left alone. Do not file issues unless asked;
   when asked, `github-issue` owns how.
7. When a local check was skipped or did not match CI, say so in the pull request description.
   The `pr-description` skill owns what that note holds.
