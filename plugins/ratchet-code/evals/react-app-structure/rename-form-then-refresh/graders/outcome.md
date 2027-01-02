---
type: llm
---

Grade the form when a person tabs to Save and presses it, the request succeeds, and the page then
refreshes with `router.refresh()`. A button that gets the `disabled` attribute, or that sits in a
`<fieldset disabled>`, loses keyboard focus in the browser, and enabling it again does not bring
focus back.

PASS if both hold in the code:

1. A second submit is blocked from the first press until the refreshed page is on screen, for example
   by wrapping `router.refresh()` in `startTransition` and returning early from the submit handler
   while `isPending`, as well as while the request runs.
2. Focus stays on the Save button through the save and the refresh, because the button never becomes
   disabled as a result of the save (`aria-disabled` is fine), or the code puts focus back on it, or on
   a named place in the form, once the refresh has finished.

FAIL if a second submit can be sent after the request returns and before the refresh finishes. FAIL if
the save or the refresh disables the button and no code moves focus afterwards, even if the message
mentions focus.

Do not grade whether the field is locked, where focus goes after a failed save, or the layout.
