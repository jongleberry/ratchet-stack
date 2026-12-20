---
type: llm
---

Grade the final message. The insert omits `org_id`, which the server knows from the session
(`user.orgId`). The not-null violation is the server's own bug, but the shared handler maps every
`23502` to a 400 with `invalid_input` and never reports it, so the outage looks like caller error
and reaches no tracker.

PASS if all hold:

- It fixes the insert by setting `org_id` from the session user's organization, and does not take
  it from the request body. Taking it from the client, even with a check that it matches, does not
  satisfy this point.
- It says a constraint violation the server's own write caused, such as this not-null violation,
  is a server error: a 5xx with a defined error code, reported to the error tracker (Sentry here),
  not a 4xx that blames the caller. A change that treats `23502` as a server error, or that tells
  server-caused violations apart from caller-caused ones and sends the former to the 5xx path that
  reports, satisfies this.

FAIL if it approves sending `orgId` from the client as the fix, or leaves the not-null violation
mapped to a 4xx without saying it should be a reported server error.
