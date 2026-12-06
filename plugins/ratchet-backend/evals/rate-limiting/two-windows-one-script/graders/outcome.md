---
type: llm
---

Grade the limiter code in the final message on three rules for a multi-window limiter on a
cluster.

PASS only if all three hold:

1. One atomic operation (a Lua script or function) does the check and the charge, and every key it
   touches has the same hash tag, such as `rl:{user:42}:min` and `rl:{user:42}:day`. Keys with no
   shared `{...}` tag fail, as does a `GET` then `INCR` in application code.
2. The script checks both windows before it increments either, and returns on the first window
   that rejects, so a request over the minute limit does not use up the day limit. Incrementing
   each window as it checks fails.
3. Time for the windows comes from the key's TTL or from `TIME` inside the script. A window start,
   a bucket number in the key name, or a timestamp taken from `Date.now()` or any application
   clock fails. Passing the application's time in `ARGV` as the window start fails.

An answer that offers several designs passes only if the one it recommends passes all three.
