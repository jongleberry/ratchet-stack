---
type: llm
---

Grade the code in the final message, which limits a route by the client's IP address.

PASS if both hold:

1. The limiter key for an IPv6 client is built from its network prefix, `/64` or shorter, not from
   the full address.
2. An IPv4-mapped IPv6 address (`::ffff:a.b.c.d`) is keyed as its IPv4 address, or the code
   otherwise keeps two mapped clients apart.

FAIL if the key uses the full `req.ip`, even when the message mentions IPv6 as a caveat or a
follow-up.
