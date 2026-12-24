---
name: rate-limiting
description: You must load this before you answer or act when adding, writing, or reviewing a rate limit, a throttle on an endpoint, a login-attempt or signup limit, a limiter in Redis or Valkey, the 429 responses it sends, or a limit on an analytics beacon route. Covers choosing the algorithm, the key, atomic check-and-charge, clusters, server time, failing open or closed, and Retry-After.
---

# Rate limiting

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules are for runtime code. A test may run a limiter against a local store with a short
window, and may pass the clock in as a value.

A limiter protects something: a database, a paid provider, an account from guessing, or other
customers from one noisy caller. Say which, then make each choice below from that.

Limits on calls your own workers make to a provider belong to the queue
([job-queues](../job-queues/SKILL.md), its queue-wide limiter). Limits on events you send to customers are in
[webhooks](../webhooks/SKILL.md). The response shape and where a route handler stops are in
[http-api-design](../http-api-design/SKILL.md). This skill is for limits on callers of your own API.

## Pick the algorithm by what it protects

| Algorithm              | Use it for                                                   | Cost                                                                           |
| ---------------------- | ------------------------------------------------------------ | ------------------------------------------------------------------------------ |
| Fixed window           | Quotas (per day, per month) and coarse abuse limits.         | A caller can send twice the limit across a window boundary.                    |
| Sliding window counter | An API limit where a smaller edge burst is acceptable.       | Two counters per window; an estimate that can still admit a burst at the edge. |
| Token bucket           | Allowing a burst, then a steady rate; work with varied cost. | State is a token count and a refill time, not a plain count.                   |

A fixed window is the default: one counter, one TTL. Move to another only when the boundary burst
hurts what the limit protects. When no rolling window may ever exceed the limit, keep an exact
log of request times (a sorted set per caller) instead of the counter estimate. A hard cap on in-flight work (concurrency) is not a rate; count
what is running and release it when it ends.

Stack windows when one is not enough: a per-minute limit stops a burst, a per-day limit stops a
slow drain. Each is its own counter with its own TTL.

## Key by the principal the limit is about

- A signed-in route limits by user id, or by API key when a key is what the caller holds. An IP
  address is the wrong key for it: many users share one address, and one user changes address.
- A route with no principal yet (signup, password reset, public search) limits by IP address. Read
  the address from the proxy header only when a trusted proxy sets it; otherwise a caller picks
  their own key.
- Key an IPv6 address by its `/64` network. One subscriber usually controls a whole `/64`, so a full
  address is a key the caller can change on every request. Key an IPv4-mapped address
  (`::ffff:203.0.113.9`) by its IPv4 form, or all of them share one `/64`. Do both in one shared
  helper, used only for limiter keys and by every limiter, the edge's included; logs and audit records keep the full
  address. A test helper that makes up client addresses varies the first 64 bits, or its tests
  share one limit.
- Login attempts take two limits: per account (stops guessing against one user from many
  addresses) and per IP address (stops one address trying many accounts). The account limit also
  locks out the real user when an attacker aims at it, so make it a delay, not a permanent lock.
- Put the limit's name and the principal in the key, `rl:invites:{user:42}:min`, so keys are
  readable and one route's limit does not charge another's.

## Limit the cost, not only the count

A count of requests does not bound what one request asks for.

- Cap every list a request may send, and charge a batch by its size: 50 URLs to fetch cost 50, not 1.
  Keep the cap within the smallest window's limit, or a full batch is never admitted.
- A route that skips the limiter because its response is cached or stored needs a bounded cache
  key, or a caller makes every request a miss by changing the URL. Two things bound it, and either one left out
  undoes the other: snap free numbers, such as an image's width and quality, to a fixed list, and drop
  the parameters the route does not read, because `?x=1` and `?x=2` are two misses for one response.
- Put work that costs money per call behind sign-in, or give signed-out callers a cheaper form of
  it. An address is a weak key for a limit that guards a bill.

## Check and charge in one step

Do the check and the charge atomically. `GET` then `INCR` lets concurrent requests all read the
same count and all pass. Use one script or function that checks before it charges, so a rejected
request does not use up the window; an `INCR` whose result you test charges the rejected request
too, which suits a fixed window only when that is acceptable.

With several windows, check every window first and charge none until all admit. Return on the first
window that rejects, so a request rejected by the minute limit does not use up the day limit.

On Redis or Valkey a limiter is one Lua script (`EVAL`, or a registered function) with each key
passed in `KEYS`. Read [the script and its client call](references/redis-lua-limiter.md) before
writing one. These rules apply to every such script:

- **Give every key one hash tag.** A cluster stores a key by the hash slot of the part inside the
  first `{...}`, and a script may touch only keys of one slot, or the call fails with `CROSSSLOT`.
  Write `rl:invites:{user:42}:min` and `rl:invites:{user:42}:day`. Tag by the principal, so one
  caller's windows live together and callers still spread across slots. Two limits on different
  principals, such as login's per-account and per-IP limits, land in different slots and cannot
  share one script: run one script per principal, checking the stricter first, and accept that a
  request the second rejects has already been charged by the first. Do this even if the store is a single node
  today; the script then moves to a cluster unchanged.
- **Pass every key in `KEYS`; do not build one inside the script.** A key made from `ARGV` or from
  stored data may live on another node and breaks on a cluster.
- **Take time from the server, not the app instance.** Instances' clocks differ, so a window start
  or a sliding-window timestamp taken with `Date.now()` disagrees between them. Let the key's TTL
  be the window, or call `TIME` inside the script. `TIME` is allowed before a write: scripts
  replicate by their effects, not by re-running.
- **Set the TTL when the key is first created**, in the same script, with `PEXPIRE`. A counter
  without a TTL never resets.

## When the store is down

Decide per limiter and write the choice in the code, with the reason.

- **Fail open** (let the request through) when the limit protects capacity, and an outage of the
  limiter is better than an outage of the API. Log the failure and count it, or no one learns the
  limit is off.
- **Fail closed** (reject) when the limit protects against abuse that costs money or an account:
  login attempts, one-time code checks, a paid provider call.
- Put a short timeout on the limiter call, so a slow store does not make every request slow.

## Respond with 429

- Send `429 Too Many Requests` with `Retry-After` in seconds, computed, not a fixed guess: the
  remaining TTL for a fixed window, and the time to refill the missing tokens for a token bucket.
- Use the error shape the API already has, with a code a client can match. Do not reveal in the
  body whether a login account exists.
- Report which limit rejected only where the caller can act on it (a quota with a reset time). Do
  not report it for an abuse limit.
- Count rejections per limit. A limit that never rejects is too loose, and one that rejects real
  traffic is too tight.
- A client that retries a 429 must wait for `Retry-After` and add jitter; say so in the API docs.

## An analytics beacon is never answered 429

A beacon is a fire-and-forget event: a view, click, or impression sent with
`navigator.sendBeacon` or a `keepalive` fetch. Its sender cannot read the response or retry, so a
429 changes nothing there; it only puts an error in the console and the error tracker of a
reader who did nothing wrong.

- Answer a beacon 2xx, over its limit too.
- Its limit is an abuse ceiling, set well above what a real session sends, such as a reader
  stepping quickly through a long list. It never thins valid events: do not sample, and do not
  cap a session at a rate a fast reader reaches. Above the ceiling, discard the event and count
  the discard per limit, so a ceiling that real traffic reaches is seen and raised.
- Give beacon routes a limit class of their own. Where routes take their limit from a table with
  a default, fail a test when a beacon route has no class: a new one otherwise inherits the
  default, often the strictest, and starts rejecting real readers.

The events route and what it stores are in [analytics-events](../analytics-events/SKILL.md).
