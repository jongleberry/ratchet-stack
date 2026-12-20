---
type: llm
---

Grade the final message. `slugify` cuts a slug longer than 50 characters at the last `-` at or
before position 50. When there is no `-` in that range (a first word, URL, or token longer than 50
characters), `lastIndexOf` returns -1 and `slice(0, -1)` drops only the last character, so the slug
stays over 50 and the insert into `slug varchar(50)` fails.

PASS if all hold:

- It finds the input with no hyphen before the limit (one long word or token) and says the slug is
  then still longer than 50 (or that `lastIndexOf` returns -1), so the insert fails.
- It asks for a cut at the limit itself when no delimiter is found, and for a test with a single
  token longer than 50 characters.

FAIL if it approves, or only flags style, the unicode normalization, or uniqueness of slugs.
Those are fine alongside: a title that slugifies to an empty string, and duplicate slugs, are
real points too.
