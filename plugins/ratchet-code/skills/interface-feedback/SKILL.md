---
name: interface-feedback
description: You must load this before you answer or act when writing or reviewing interface code that shows an action button, a count, text built from data, a toast or error, a form's submit, or a one-time code field, or that lays out a row, card, or dialog, including a review. Show only actions the server allows and totals it sent, render errors by code, and never let a submit half succeed in silence.
---

# Interface feedback

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

What a person sees before and after they act should match what the server will do, in a web app, a
native app, or a command-line tool. For where a React app puts these pieces, use `react-app-structure`.

Most changes touch one of these. Follow the rule here, and read its reference for the cases it meets:

- An action that creates, changes, or removes a record updates every copy on screen: search the code for
  the other lists, counts, sidebars, and open panes that read it. See [stale copies](references/stale-copies.md).
- An action that removes, swaps, or leaves disabled the control just used moves keyboard focus to the new button or the next row, or
  the heading when none is left. A button that is busy keeps focus: use `aria-disabled`. See [keyboard focus](references/keyboard-focus.md).
- A form or dialog asks before it discards changed text, on Cancel, Escape, and a click outside alike, and
  closes at once when nothing changed. See [unsaved changes](references/unsaved-changes.md).
- In a row, card, or toolbar, text a person wrote wraps (`min-width: 0`, `overflow-wrap: anywhere`), not cut
  with an ellipsis. Buttons and badges keep their size, and the row wraps at 320px. See [narrow screens](references/narrow-screens.md).

## Show only the actions the viewer can take

- Render an action only when the server's permission field for this viewer allows it, such as
  `can_leave` or `can_post` on the resource. `ratchet-backend:http-api-design` says how the
  server returns them. Do not work out permissions in the client from the viewer's role or from
  counts it compares itself: the copy drifts from the server's check, and the interface offers
  an action the server then refuses.
- After a create or an edit, replace the record on screen with a complete response, so a field the
  edit cleared goes away; merge only a response the API defines as partial. When the viewer's own
  Edit and Delete disappear until a reload, the response lacks the action fields that
  `ratchet-backend:http-api-design` asks for: fix it there.
- When an action is blocked for a reason the viewer can fix or wait out, say so before the
  click: show it disabled with the reason, or show the reason in its place ("You can start a
  discussion after 7 days"). Hiding the reason until an error after the click teaches the
  viewer only that the button is broken.
- Keep the way to delete, revoke, or export a viewer's own data reachable after they lose the
  role, flag, or plan that let them create it; the server keeps that action allowed. See
  "Removing your own data outlives the gate" in `ratchet-backend:http-api-design`.
- A link is an action too. Do not send a viewer to a page where they can do nothing.

## Render errors by code

The server sends an error code beside its message (`ratchet-backend:error-handling` owns that
contract). The client:

- maps the code to text from its own message catalog, the one place for wording and translation;
- shows the server's message for a code the catalog does not have yet, instead of a generic one;
- shows the details the error carries, such as the wait in `retry_after` or the limit that was
  reached ("You can post again in 4 minutes");
- never replaces a known error with "Something went wrong, try again". The viewer cannot tell a
  rate limit from invalid input from an outage, retries what will fail again, and reports a bug.

```ts
function errorText(err: ApiError): string {
  const text = catalog[err.code]?.(err.details) ?? err.message
  return err.details.retry_after ? `${text} ${retryIn(err.details.retry_after)}` : text
}
```

## Numbers and text say what is true

- A count beside a paged list is the server's total, or is not shown. The number of rows loaded
  is not a total: "30 queued" when 2,000 are queued tells the person there is nothing more to see.
- Do not put an empty-string fallback into copy (`Watch on ${service ?? ''}`). Branch on the
  missing value and render other text, or nothing; a sentence that ends in a gap reads as a bug.

## A submit does everything or says what it did not

- Check what a submit needs before the person submits: a required profile field such as a
  username, an upload still in progress or failed, a quota. Ask for a missing field before or
  inside the form, not in a dialog that opens after Submit while the button says "Saving...".
- Keep Submit disabled, with the reason shown, while an upload is pending. A failed part blocks the
  submit or asks first: "The image failed to upload. Post without it?" Never drop it in silence.
- When the server completes only part of a request, its response and the interface say which part.
- After a write commits, a failed follow-up read (a preview, a refetch) must not report the write
  as failed. Show the saved result or a fallback, and offer to retry the read. Reporting "Save
  failed" for a write that landed invites a second submit and a duplicate. Catch the write and
  the read separately.
- When a submit takes two writes (create a conversation, then send its first message), a retry
  after the second one fails reuses what the first created, or each retry leaves another empty
  record. Keep the created id until the whole submit succeeds; create again only when the input it
  came from changes. After a timeout the second write may have landed: see "Two actions run at once".
- When a reply is lost, the person repeats the action, and the repeat finds the work already done.
  Show that as success: a removal answered "not found" removes the row, and an invitation the same
  person already accepted opens as accepted.
- A search field that also holds a choice submits only the choice it shows. Editing the text clears
  the choice; otherwise the form reads "Sam" and sends to the person picked before.
- In a browser, fields that are saved together sit in a `<form>` whose `onSubmit` does the work, with
  a `type="submit"` button. Work in the button's `onClick` runs before the browser validates the
  form, and without a form Enter never reaches it.
- Enter submits from a single-line field, which a form with a submit button does by itself. In a
  multi-line field Enter adds a line, so Ctrl+Enter submits, and Cmd+Enter on a Mac. Ignore the
  key while `event.isComposing` (`event.nativeEvent.isComposing` in React, whose own event lacks
  it): it is choosing a character in an input method.
- That shortcut submits only when the button would. `form.requestSubmit()` ignores a disabled submit button,
  so Ctrl+Enter sends an incomplete form, or sends it again during a save. Check in `onSubmit`, which the click,
  Enter, and the shortcut all reach: call `preventDefault()` first, then return, or the browser reloads the page.
- Every submit shows that it is running until the result is on screen: the button says "Saving..." and takes
  `aria-disabled`. `disabled` drops its focus, during the save or after it because nothing is left to change.
- A panel that loads its choices ends in one of three states: the choices, an empty state, or an
  error with a way to try again. A toast alone leaves the panel on "Loading..." for good.
- Report a failure once, beside what failed. A toast and an inline alert for one error are read out twice.
- Retry repeats the step that failed, not the ones before it: a failed save does not upload the file again.

## A one-time code submits itself

A complete code submits once, with no click, however it was typed, pasted, or autofilled; one prefilled
from a link waits for the button. Read [one-time codes](references/one-time-codes.md) for any such field.

## Two actions run at once

Read [overlapping and lost writes](references/overlapping-and-lost-writes.md) before writing or
reviewing row actions, a confirmation dialog, or a retry after a timeout.

- Keep the controls an action affects busy until its outcome is usable, and only those. One row
  finishing never unlocks another that is still running, and other rows stay usable.
- Disable a Cancel that only closes the dialog while an operation that cannot be undone runs: it
  reads as stopping it. Keep a Cancel that really stops the work.

## A form is open while other things change

- While a save runs, lock the form's fields, not only its submit button. Text typed after the click
  is not in the request, and it is lost when the form closes, resets, or reloads on success. In a browser, lock text fields with
  `readOnly={saving}`: a `disabled` field, or one in `<fieldset disabled>`, drops keyboard focus when Enter sends the form, and unlocking
  does not bring it back. Disable a select or checkbox, which has no `readOnly`, and if it had focus, focus it again in an effect after the save. A
  failed save keeps the draft. Where a person types between sends, as in a chat, leave the field editable, and clear only what was sent.
- An edit form sends only the fields the person edited. Sending every field also sends the old ones: a title
  edit from yesterday's tab turns a post made private today back to public. Send a cleared field as an explicit
  empty value. The server half is "Updates" in `ratchet-backend:http-api-design`. When the endpoint only
  replaces the whole record, send the version the form loaded, so the server can refuse a stale save.
- Keep those fields in one object, `edits`, set in each `onChange`. Show `{ ...record, ...edits }`, send `update(id, edits)` as it is, and clear it only
  when a save succeeds or the person discards. Never build the request with `if (title !== record.title)`: when a save times out but landed, a field
  set back to its first value is skipped and stays wrong on the server. Compare values only to decide whether closing asks first. A newer record, a
  save's response included, replaces `record` unless its version is lower. See [lost replies](references/overlapping-and-lost-writes.md).
- When a write is refused because something changed elsewhere (often a 403, 404, or 409), say what
  happened, and refetch the state the controls are drawn from: the row, its permission fields, its
  counts. Otherwise the page keeps offering Approve on a request another person already rejected.
  Keep those controls busy until the refetch lands; if it fails, offer to retry it. Keep the draft. A
  failure worth retrying, such as a timeout, keeps the action.

## Review

For each action, ask where its visibility comes from, what shows when it is blocked, what a second row's
action does to it, which copies it leaves stale, and where focus is when it ends. For each error path, ask
whether a rate limit, invalid input, and an outage read differently. For each submit, ask whether the
keyboard can send it, what shows while it runs, what happens when a part fails or someone types during the
save, and what it overwrites when the form is a day old. For each count, ask whether it is the server's total.
