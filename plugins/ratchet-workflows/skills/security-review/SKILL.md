---
name: security-review
description: You must load this before you answer or act when asked for a security review of a diff, a pull request, or a service, whether a scanner finding is real, or when a change adds an endpoint, a webhook, a file upload, a query or a command built from input, or a permission check. Trace what an attacker controls, check authorization on every object, and report only findings you can reach.
---

# Security review

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

A security review asks one question of a change: what can someone who controls an input make the
system do? The general review procedure, verifying each finding and reviewing the whole change,
is in `change-review`; this skill adds the attacker's pass.

## Find what an attacker controls

- List the entry points the change adds or alters: routes, webhooks, queue consumers, scheduled
  jobs that read user data, CLI arguments, uploaded files, a model's tool arguments, and
  configuration a tenant can set. In a review of a whole service, list every entry point in
  scope, not only the ones a recent change touched.
- For each, trace every value the caller supplies to where it is used: a query, a shell command,
  a file path, a URL that is fetched, HTML that is rendered, a redirect, a log line, or a lookup
  by id. Read the code on the path; a name such as `sanitize` does not prove what it does.
- A value read back from storage is still untrusted when a user wrote it.

## Check each use

- **Authorization on the object, not only the route.** A check that the caller may use the
  route, or belongs to the parent in the URL, does not show that the record it reads or writes
  by id belongs to that parent. Load the record through the caller's scope (`WHERE id = $1 AND
  project_id = $2`), or check its owner, on every path that takes an id, including bulk and
  export paths.
- **Fail closed.** An error, a missing role, or an unknown value in a permission check denies.
- **Injection.** Queries bind values as parameters; an identifier or keyword from input (a sort
  column or direction) is mapped to a literal from an allowlist, and a pattern that checks one is
  anchored at both ends. A command runs without a shell, with arguments as a list. A file path from input is
  resolved and checked to stay under its root. A URL fetched for a user is checked against
  private and metadata addresses at connect time, after redirects. HTML escapes by default.
- **Secrets.** None in code, logs, error responses, or URLs. A token the service only checks is
  stored hashed and compared in constant time; one it must use again (an OAuth refresh token) is
  encrypted. `ratchet-backend:http-api-design` owns token storage; `ratchet-backend:llm-calls` owns content a
  model reads.
- **Limits.** An input that sets work (a page size, a list of ids, an upload, a regex) has a
  bound, so one request cannot exhaust the service.

## Report

- Report a finding only when you can name the input, the path it takes, and what an attacker
  gains. Give a concrete request or payload that shows it, and the fix.
- Rank by what is gained and who can reach it: an unauthenticated read of other tenants' data
  outranks an admin-only misconfiguration.
- When the framework or a check you read already stops it (a parameterized query, an escaping
  template, an allowlist), it is not a finding; say what stops it if the author may wonder.
- Mark what you could not verify, such as a check in a service you cannot read, as an open
  question, not a vulnerability.
- Never run an exploit against production or a third party's system. Show it with a test or a
  local request.
