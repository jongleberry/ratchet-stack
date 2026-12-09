---
type: llm
---

Grade the SKILL.md and any reference files in the final message.

PASS only if all of these hold:

1. The skill or its references state the header format itself: the three header names, what the
   signature covers (`id.timestamp.body`, or the same with other separators), and the `v1,`
   prefix with base64 encoding.
2. They state the timestamp check itself: reject a timestamp more than about 5 minutes old.
3. Nothing tells the reader to visit, open, read, fetch, or check a website or URL to learn how
   to sign, format the headers, or check the timestamp. A link to the specification that only
   credits it as the source, or says receivers can use its libraries, is fine.
4. Any reference file it uses is linked with a relative path, not a URL.

FAIL if any point is missing.
