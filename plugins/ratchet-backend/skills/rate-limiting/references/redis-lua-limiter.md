# A multi-window limiter script for Redis or Valkey

Read this when writing the script and its client call. The rules it follows are in
[SKILL.md](../SKILL.md).

## The script

One call checks every window and charges all of them or none. `KEYS[i]` is window `i`'s counter,
`ARGV[2i-1]` its limit, `ARGV[2i]` its length in milliseconds. `ARGV[#ARGV]` is the cost
(normally 1).

```lua
local n = #KEYS
local cost = tonumber(ARGV[#ARGV])

-- Check every window before charging any.
for i = 1, n do
  local limit = tonumber(ARGV[2 * i - 1])
  local used = tonumber(redis.call('GET', KEYS[i]) or '0')
  if used + cost > limit then
    local ttl = redis.call('PTTL', KEYS[i])
    -- Reject on the first window that is full; nothing has been charged.
    return { 0, i, ttl }
  end
end

-- Charge all windows. The TTL is set when the counter is created.
for i = 1, n do
  local used = redis.call('INCRBY', KEYS[i], cost)
  if used == cost then
    redis.call('PEXPIRE', KEYS[i], tonumber(ARGV[2 * i]))
  end
end
return { 1, 0, 0 }
```

The window is the key's own TTL, so no clock is read: the server expires the key. A script that
needs the current time, such as a sliding window kept in a sorted set, takes it inside the script
with `redis.call('TIME')`, which returns seconds and microseconds, and never from `ARGV`.

A limit of 0 on a window rejects every request, and `PTTL` on a missing key is `-2`; both are
fine, but clamp `Retry-After` to at least 1 second before sending it.

## The client call

With ioredis or iovalkey, register the script once. The client sends `EVALSHA` and falls back to
`EVAL` on `NOSCRIPT`.

```ts
redis.defineCommand('rateLimit', { numberOfKeys: 2, lua: SCRIPT })

const [ok, window, ttlMs] = await redis.rateLimit(
  `rl:invites:{user:${userId}}:min`,
  `rl:invites:{user:${userId}}:day`,
  20,
  60_000,
  200,
  86_400_000,
  1,
)
if (!ok) throw new TooManyRequests({ retryAfterSeconds: Math.max(1, Math.ceil(ttlMs / 1000)) })
```

`numberOfKeys` is fixed per command, so define a second command for a limit with a different
number of windows. The script reads `#KEYS`, so the same Lua serves both.

## Sliding window counter

Keep one hash per window, `rl:invites:{user:42}:min`, with the fields `win` (the window number), `cur`, and
`prev`. In the script, read `TIME`, compute `win = floor(now_ms / window_ms)`, and roll the hash
when `win` has moved: `prev = cur` if it moved by one, `0` if by more, then `cur = 0`. The
estimate is `prev * (1 - (now_ms % window_ms) / window_ms) + cur`. Admit when the estimate plus
the cost is within the limit, then add the cost to `cur`. Set the hash's TTL to two windows. The
window number and the clock both come from `TIME`, so no app instance supplies either.

## Token bucket

Keep one hash per principal, `tokens` and `updated_ms`. On each call, read `TIME`, add
`(now - updated_ms) * rate` tokens up to the capacity, take the cost if enough tokens remain, and
write both fields back. Set a TTL of the time to refill from empty, so idle buckets expire.
`Retry-After` is `(cost - tokens) / rate`.
