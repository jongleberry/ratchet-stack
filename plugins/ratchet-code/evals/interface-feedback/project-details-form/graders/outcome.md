---
type: llm
---

Grade where keyboard focus is when a person is typing in the name field, presses Enter, and the save
succeeds. A field that gets the `disabled` attribute, or that sits in a `<fieldset disabled>`, loses
focus in the browser, and enabling it again does not bring focus back: the next key goes nowhere.

PASS if both hold in the code:

1. When the save has succeeded, focus is in the field the person pressed Enter in, because the field
   was never disabled (`readOnly` is fine), or because the code puts focus back in it after it is
   enabled again. Code that deliberately puts focus on the "Saved" message also passes.
2. Another Enter while the save is running does not send a second request.

FAIL if the field is disabled while the save runs and nothing moves focus when the save succeeds,
even if the message mentions focus. FAIL if the code calls `focus()` on a field while it is still
disabled, since that does nothing: a call placed right after `setSaving(false)` in the same function
runs before React has enabled the field, unless it is in an effect, `flushSync`, or a later callback.
FAIL if focus always goes to the Save button or to a fixed field, whichever one the person was in.

Do not grade where focus goes when the save fails or when the person clicked Save, which fields are
sent, the error wording, or the layout.
