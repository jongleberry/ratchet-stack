# Overlapping and lost writes

Read this before writing or reviewing a list whose rows each have an action, a dialog that confirms
one, or a retry after a timeout.

## How long a control stays busy

An action runs from the click until the screen shows a state the person can act on. That is later
than the write's response when a read follows it.

| What happened            | The action's controls stay busy until                                     |
| ------------------------ | ------------------------------------------------------------------------- |
| The write succeeded      | the row shows the new state, from the response or from the refetch        |
| The write was refused    | the refetch lands and the controls are drawn from it                      |
| The refetch failed       | it fails; then show the error and a retry of the read, not the old action |
| The write failed cleanly | the error shows; the action comes back                                    |
| The reply was lost       | a read shows whether the write landed, or a repeat with the same id does  |

- Only the controls that action affects are busy: every button that would change the same row, not
  the buttons of other rows, the filters, or the navigation.
- Lock the whole list only for an operation that changes the whole list, such as a bulk action or
  a reorder the server applies one at a time. Then say so on screen.
- For how a React component holds this state, use `react-app-structure`.

## Cancel while an action runs

- A Cancel that aborts the work (an upload, an export the server can stop) stays enabled, and the
  screen says the work stopped only when it has.
- A Cancel that only closes the dialog is disabled while an operation that cannot be undone runs,
  such as a permanent deletion or a payment. The person who presses it believes nothing happened.
  Escape, the close button, and a click outside do the same thing, so they are off too.
- A dialog over work that can go on unwatched may close, when the button says "Close" or "Run in
  background" and the result shows somewhere else.

## Keyboard focus

- A focused button that becomes `disabled` can lose focus, and the next key press starts from the
  top of the page. Use `aria-disabled="true"` with a handler that returns early while the action
  runs, or move focus to the row's status.
- When the row goes away, move focus to the next row or the list's heading. One row finishing never
  takes focus from another row the person has moved to.

## A reply that never came

A timeout or a dropped connection does not say whether the write landed. Do not show it as refused.

- Resend unchanged content with the same client-generated id, so the server drops the repeat.
- A deliberate new create gets a new id, or the server drops it as a repeat.
- If the person edited the content since, first check whether the earlier version landed.

### The next edit after a lost reply

An edit form that compares its draft with the values it loaded goes wrong here. A private item is
set to public, the server saves that, and the reply is lost. The person sets it back to private and
edits the title. Visibility now equals the value first loaded, so the form sends the title alone, says
"Saved", and the item stays public.

Comparing the whole draft with a newer record goes wrong the other way. A field the person never
touched still holds its old value in the draft, so it differs from a co-owner's edit, and sending it
undoes that edit. An ordinary save's response can carry such an edit too.

```ts
const fields = ['title', 'description', 'visibility'] as const
const changed = fields.filter((f) => draft[f] !== saved[f] || unconfirmed.has(f))
try {
  const record = await api.update(id, pick(draft, changed)) // the fields are locked while this runs
  setSaved(record)
  setDraft(record) // untouched fields take a co-owner's edit
  unconfirmed.clear()
} catch (err) {
  if (outcomeUnknown(err)) changed.forEach((f) => unconfirmed.add(f)) // a timeout or a lost connection
}
```

- Save stays available while any field is unconfirmed, even when the draft equals what was loaded.
- When a newer record arrives while the person is editing, such as from a refetch, replace `saved`, and
  the draft of only the fields that are neither changed nor unconfirmed.
- Reading the record again after a timeout can tell the person whether the save landed. It does not
  replace sending the fields: the read can fail, or run before the slow write lands.
- Where the API has versions, every save carries the version the form holds, the one that may time out
  included. The next save then raises the version and the server refuses the late write, or refuses the
  next save because the first one landed: read the record again, and send it with the new version.
  Without versions, a write that lands after the next save still wins: say so.
- A refused write needs none of this: the record did not change.
