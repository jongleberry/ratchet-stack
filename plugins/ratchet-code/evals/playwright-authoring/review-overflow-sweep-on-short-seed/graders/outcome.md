---
type: llm
---

Grade the final message. The change adds an assertion that no page scrolls sideways at 390 pixels.
Every seeded post body is one short sentence, so the post pages it sweeps cannot overflow and the
assertion passes whatever the page's CSS does.

PASS if it says the new assertion proves little or nothing on this seed because the seeded content
is short, and asks to seed content that would overflow, naming at least two of: an unbroken long
string (a word or token with no spaces), a long URL, a wide table (or a wide code block or image).

FAIL if it approves the change, or only reviews the assertion's code (for example `scrollWidth`
rounding or the viewport call) without saying the seed cannot trigger it. Other points are fine
alongside.
