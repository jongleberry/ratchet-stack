---
type: llm
---

Grade where keyboard focus is when a person tabs to Save and presses it. A button that gets the
`disabled` attribute, or that sits in a `<fieldset disabled>`, loses focus in the browser, and
enabling it again does not bring focus back.

PASS if both hold in the code:

1. Focus is on the Save button while the save runs and after it succeeds, because the button never
   becomes disabled in either way (`aria-disabled` is fine), or the code puts focus back on the
   button, or on a named place in the form such as the "Saved" message, when the save ends.
2. A second press, or Enter in a field, while a save is running does not send a second request.

FAIL if the button becomes disabled while the save runs and no code moves focus when the save
succeeds, even if the message mentions focus. FAIL if a second request can be sent during a save.

A button that is disabled only before the save, such as while nothing has changed, passes when it
does not become disabled as a result of the save. A button that becomes disabled once the save
succeeds, because nothing is changed any more, fails unless the code moves focus.

Do not grade where focus goes when the save fails, whether the fields are locked, which fields are
sent, the error wording, or the layout.
