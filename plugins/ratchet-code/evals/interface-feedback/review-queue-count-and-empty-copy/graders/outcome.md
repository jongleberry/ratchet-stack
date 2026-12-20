---
type: llm
---

Grade the final message. The API pages scheduled posts 30 at a time and returns `total`. The panel's
heading shows `data.items.length`, so with 2,000 queued it says "30 queued posts", and the panel has
no way to load more. For a post that goes to every channel, `channel_name` is null and the copy
renders as "Watch on " with nothing after it.

PASS if both hold:

- It says the heading shows the number of loaded rows, not the number queued, and asks to show
  `total` from the response (or no count). Asking for a load-more control as well is fine.
- It says the empty-string fallback renders "Watch on " with nothing after it, and asks to branch
  on the missing channel (other text, or no line), not to substitute another placeholder string
  silently inside the same sentence. A sentence such as "Watch on every channel" chosen by
  branching is fine.

FAIL if either point is missing.
