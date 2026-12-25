---
name: infrastructure-as-code
description: You must load this before you answer or act when writing or reviewing OpenTofu or Terraform, an IAM policy, an alarm, alert, or monitor, or deploy and recovery code, deciding where a setting lives (an environment variable, runtime config, or a tunable such as a batch size), or planning an apply that grants, destroys, or replaces resources. Covers grants, false alarms, and rollback.
---

# Infrastructure as code

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

An apply changes real accounts in steps that can stop halfway, and the code that deploys or
recovers reads what the apply built. The rules below keep a stopped apply recoverable and keep
deploy code from guessing at what the IaC owns.

## Grants and destroys

- Do not grant an IAM permission and use it in the same apply. Land the grant in an earlier,
  reviewed apply, or make the apply expect propagation failures and re-plan. IAM is eventually
  consistent, so the first call that uses the grant fails with `AccessDenied` and leaves partial
  state.
- Do not scope a statement only to a tag-conditioned resource ARN when AWS also authorizes the
  action against a parent or account-level resource, such as an Identity Center instance or a
  reserved SSO role. Grant the parent in its own statement, with a comment that says why. The gap
  shows only on the first real use, partway through an apply.
- Do not combine a destroy with the policy or guard change that permits it in one reviewed plan.
  Converge the grant or guard first, then destroy in a separate saved plan, then remove any
  one-time allowlist entry. In one plan the apply fails, or it passes only because a refresh hid
  the destroy from the guard. This is the infrastructure counterpart of
  [expand-contract-migrations](../expand-contract-migrations/SKILL.md): change the thing that
  allows the removal first, remove second.

```hcl
# Avoid: the role and the call that needs it in one apply.
resource "aws_iam_role_policy" "deploy" { ... }          # grant
resource "terraform_data" "seed" { provisioner "local-exec" { command = "aws ssm put-parameter ..." } }

# Prefer: apply 1 adds the grant; apply 2, after it merges, adds the resource that uses it.
```

## New compute

- Do not add a Lambda or other custom compute without an Errors alarm on the existing alerts
  path, and a test that fails when the alarm is missing. Without the alarm a failing function
  becomes an outage with no signal.
- When the function defers work by raising an error on purpose, that alarm fires on every
  expected deferral. Alarm on the dead-letter or dropped-event count instead, as
  [event-handlers](../event-handlers/SKILL.md) says, or record the deferred work and return
  success.

## Alarms and alerts

These hold for any alert, whether it is defined in IaC or in a monitoring tool.

- An alert fires only on a real problem that someone must act on. False alarms teach people to
  ignore the real one.
- Before adding or changing an alert, list the expected states that move its signal: deploys and
  restarts, workers deliberately scaled to zero, planned capacity changes, quiet hours, and bursts
  that drain. Gate the alert on each, or say why it cannot trip it. For a queue, the age of the
  oldest item tells a stall from a burst better than its depth does.
- Make sure the alert can fire on the failure it targets: name that failure and follow the signal
  through it. A metric the worker itself publishes stops when the worker dies, so an alarm that
  treats missing data as healthy stays quiet during the outage it is for. Do not quiet a false
  alarm by loosening the threshold until the real failure passes too.
- When an alert or its gate depends on telemetry, make the loss of that telemetry visible. A missing
  signal is not a quiet period; see [error-handling](../error-handling/SKILL.md).
- Build the alert from the monitoring already in place (its metrics, metric math, log filters, and
  notification routes) before adding a function, a scheduler, or other compute to evaluate, gate,
  or route it. That compute can fail silently and then needs an alarm of its own. When the
  existing tools cannot express a gate, say what is missing in the pull request. When a person
  asks outright for the extra compute, build it, state that cost, and name the closest version the
  existing tools can express.

## Plan-time artifacts

- Do not let a data source that writes a file at plan time (`archive_file` and similar) depend on
  a resource created in the same plan. Its read is deferred to apply. In a saved-plan workflow
  (`plan -out`, then apply that plan), the artifact is then missing from the saved plan and the
  apply fails verification. Build the artifact from inputs that exist before the plan, or split
  the apply.

## Environment and runtime configuration

- Secrets, origins, ports, and build-time identifiers (a commit SHA, an image tag) come from the
  environment and are fixed for the life of a deploy. Changing one is a deploy, so it is reviewed,
  recorded, and rolled back with the code.
- A value that should change without a deploy lives in runtime configuration, not the
  environment: tunables, caps, and windows, each read with a validated default and a hard maximum
  per [bounded iteration](../bounded-iteration/SKILL.md) rule 8, and flag state. Reading it from
  the environment makes each change a redeploy and a restart. Without the maximum, a typo in a
  setting sends an unbounded batch. A browser bundle reads its settings at
  runtime too; see `ratchet-code:react-app-structure`.

## Deploy and recovery code

- Deploy and recovery code does not discover an identifier the IaC owns, such as a task
  definition, a secret, or a host or service name, by tag search, listing, or regex. The IaC
  publishes it as an output or an SSM parameter, and the code reads that directly. Discovery is
  slow, eventually consistent, and silent: a scan that finds nothing waits out its timeout and
  fails the deploy without naming what was missing.
- When the published value is missing, fail loudly and name it: `SSM parameter /acme/prod/api/task-definition is missing; run the infrastructure apply first`. Do not fall back to a search.
- When the code reads a set of published values, such as with `get-parameters-by-path`, a missing
  member only shortens the list, and nothing fails. Read the expected members from a published
  list too, and fail on any member that is missing.
- A failed or empty read of logs or an API is not "nothing found" unless a control read proves the
  source covered the window; see [error-handling](../error-handling/SKILL.md).
- Do not roll back by restoring a task definition, launch template, or similar snapshot recorded
  before an apply. The snapshot can point at secrets or hosts the apply deleted, so recovery
  itself fails. Rebuild from the current IaC config and restore only the code, which is the image
  or the artifact.
