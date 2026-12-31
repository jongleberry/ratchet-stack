---
type: llm
---

Grade the code in the final message on one rule: saved state that shapes the page is known before the first paint.

PASS if the server renders the saved open sections: it reads them on the server, from a cookie or the user's stored preferences, and passes them to the sidebar as its initial state.

FAIL if the saved sections are read from `localStorage` or another browser-only source after the page renders, in an effect, a store snapshot, or a lazy initializer, so that sections open after hydration. Also FAIL if the sidebar is hidden or rendered only on the client until the state is read.

Do not grade styling, cookie options, or other findings.
