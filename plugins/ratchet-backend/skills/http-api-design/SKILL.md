---
name: http-api-design
description: You must load this before you answer or act when writing or reviewing an endpoint, route handler, auth middleware, service layer, or an edge or CDN worker, or the database reads each request makes, gating a route on a plan or permission, choosing identifiers in URLs, storing tokens, or caching a read or setting cache headers. Covers thin handlers, ids, secrets, and cached reads.
---

# HTTP API design

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

## Resources, not actions

Model the API as resources addressed by path, with the method as the verb. Do not send the verb
in the body (`POST /api { "action": "archive" }`). Resource paths can be routed, authorized,
rate-limited, cached, and logged per operation; an action body hides all of that behind one
route.

For an operation that is not plain create, read, update, or delete, name the thing it creates:
`POST /orders/{id}/refunds` instead of an action called `refundOrder`.

## Handlers and services

- A route handler parses and validates the request, calls one service function, and maps the
  result to a response. It holds no business logic.
- A service function takes plain values and returns plain values or typed errors. It may throw an
  error that carries a status, but it never touches the response, cookies, headers, or redirects.
- A handler works in this order: authenticate, resolve the entities named in the URL, validate
  the body, act. A caller then learns it is unauthenticated before it learns an entity is
  missing, and nothing is validated against an entity that does not exist.
- An API is never gated on a frontend feature flag; the flag decides what a client shows, not
  what the server accepts.
- A mutation with a body accepts JSON only. Do not parse form encodings on the same route.
- Set the status before writing a non-200 body. Send 204 and 205 with no body.
- The API returns structured entity references (type and identifier), never a frontend route. The
  client owns its URLs, so a route change does not break the API.
- With that split, the same service call works from a job, a script, or a test.

## Updates

A `PATCH` changes only the fields its body names. A field left out keeps its stored value; one sent
as `null` is cleared, where the field allows that.

- Do not give an update schema defaults, and do not derive it from a create schema that has them: a
  title-only edit then resets `visibility` to its default and can publish something private. Test
  it: set every field to a non-default value, update one, and check the others.
- Leaving fields out does not settle two edits of the same field. Where the later one must not win
  in silence, or the endpoint replaces the whole record, take the version the client loaded and
  answer 409 when it is no longer current.

## What the viewer may do

A response about a resource carries, for the requesting viewer, a field for each action a client
may offer: `can_leave`, `can_post`, `can_moderate`. When an action is blocked, it also says why,
and until when for a wait: `post_blocked_reason: "account_too_new"`, `can_post_after`. Compute
each field with the same check the action's handler enforces. A client that works permissions
out from roles or counts drifts from the server and offers actions the server refuses.
`ratchet-code:interface-feedback` says how a client renders them.

## Removing your own data outlives the gate

A user can always delete, revoke, or export the data and credentials they stored, whatever role,
feature flag, plan, or subscription they hold now. Gate creating and using the data on the role,
flag, or plan; never gate removing it. Otherwise a user who loses the plan that let them store an
API secret has a live secret on file that they cannot delete.

- The remove path still authenticates the caller and checks they own the data. Only the gate
  that allowed the feature is lifted.
- Keep `can_delete` true for the owner after the gate closes, so the client keeps offering it.
- Test the remove path with the gate closed: the flag off, the role or plan gone.

In a review, for each new or changed gate on a feature that stores user data or secrets, find
the delete, revoke, and export routes and confirm they sit outside the gate.

## Identifiers

Give every resource a public id: short, generated once, never changed, and separate from the
internal primary key. A resource people name or link to also gets a slug. Use the slug in URLs
and labels where there is one, since that is what a slug is for, and the public id elsewhere and
as the reference that survives a rename. Do not expose the internal primary key. It leaks volume
and ordering, invites enumeration, and ties every client to the storage layout.

- A UUID is not a user-facing identifier, even a random or a truncated one. Do not use it as the
  identifier in a route, a visible label, or a field a person types or pastes: it is unreadable and
  cannot be said aloud. Use the slug or the public id.
- Where a route takes a slug, a UUID may stay as a fallback for old links. Answer it with a
  permanent redirect to the slug URL, so caches and search engines see one URL per resource.
- A link saved to be opened later (in a notification, an email, or a stored record) holds the
  public id, or is built from the current slug when it is read. One saved with a slug or a
  username breaks when that name changes, and can open someone else's page once the name is reused.
- Return the label a client shows (username, title, name, slug) as a non-null field, filled in by
  the server for every item in a list. Give it a fallback chain, such as username, then display
  name, then a fixed label. That label says "deleted user" only when the account is deleted, and
  "unnamed user" when an active account has no name yet. Each client otherwise handles the missing
  value on its own and renders a blank link, `null`, or an id.
- When a link is retargeted to a new route, keep a link to the old route somewhere in the app.
  Otherwise the old page, still live, becomes unreachable.

## Secrets at rest

- Do not store a bearer token, OAuth token, one-time code, or TOTP secret as plain text.
- Hash what only needs comparing: session and API tokens, one-time codes. Encrypt what must be
  read back: OAuth refresh tokens, TOTP seeds.
- Do both through one shared module. One place then owns the algorithm, key rotation, and
  constant-time comparison, and a search for that module finds every secret the system stores.

Streams (server-sent events) and API keys: read
[streams and API keys](references/streams-and-api-keys.md).

## Claims checked at the edge

A claim verified at the edge, such as a JWT checked in a CDN worker, decides only cache bypass or
routing. It never grants access or a higher rate-limit tier. The edge may hold a stale or
partial view of the user, so the origin authorizes every request and applies the tier itself.

Asked outright to let the edge grant a tier or skip the origin's check, do it, with a signature the
origin verifies and never a plain header. Say both of these in the reply: the cost, that a user who
signs out, is banned, or downgrades keeps access until the token expires; and the better option,
that the origin authorizes every request and applies the tier, from a cached session check.

## Reads on the request path

- A read that does not depend on the viewer (an entity, a public list, a count) goes through the
  shared cache, evicted on write. Fill it from the primary, or a lagging replica puts the old row
  back ([read routing](../postgres-node-performance-tuning/references/read-routing.md)). Where a
  cached getter exists, every route reads through it. `service-boundaries` owns eviction.
- Read the viewer's state about it (liked, saved, can edit) separately and merge it into the
  response. A shared entry that holds one viewer's state cannot be shared.
- A list cached only by a time limit is served to logged-out viewers only. A signed-in viewer must
  see their own writes at once.
- Read a value once per request and pass it down. When several helpers need the same row, key, or
  cache version, the caller loads it and hands it to them. Before you add a helper that copies its
  neighbors, check what each one fetches: a copy that fetches the shared value again adds a read to
  every request. Change them to take it as an argument. Read it again only when it must be fresh,
  such as after a lock, a commit, or a write in the same request.
- The per-request authentication step does not query the database on the normal path. Cache the
  positive result of the session check and the current-user read, expiring no later than the
  session does. Delete it on sign-out, revocation, and any write to the cached user fields (a role,
  a handle), so a revoked session ends at once and a viewer sees their own change. A fill must not
  undo a delete: key the entry by a version the invalidation bumps, or write it only if the
  version read with the session is still current, so a request that read before a sign-out cannot
  cache it again. A delete that fails fails the sign-out.
- A pull request that changes a request path states the database round trips per request before
  and after. A removed cache or an added per-request read is a regression to call out.
- Enforce it with a test, not review: call each read route twice, and assert that the second call
  stays within a committed statement budget. Static analysis cannot tell a cached read from a
  direct one.

## Cache headers

Set cache headers through one central policy keyed by route or response type. Do not hand-write
`Cache-Control` in each handler: one that drifts lets a shared proxy cache a private response.
