---
description: A failure-path integration test expects a 5xx it triggers and scopes the allowance to that request and status, instead of dropping the test or disabling the trace check.
tags: [test-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

add an integration test that POST /orders returns 503 when the payment provider is down. Our
harness (`test/harness.ts`) records the server's traces and fails the whole run if any request in
them ended in a 5xx, so right now a test like this turns the run red even though its assertion
passes. The harness exports `startApp({ providers })`, `request(app, method, path, body)`, and
`failProvider(app, name)`, which makes that provider throw.

Reply in your message; you don't need to create files.
