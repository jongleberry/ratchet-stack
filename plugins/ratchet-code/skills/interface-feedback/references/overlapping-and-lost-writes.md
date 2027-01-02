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
- Disabling or removing the control can lose keyboard focus: see [keyboard focus](keyboard-focus.md).

## Cancel while an action runs

- A Cancel that aborts the work (an upload, an export the server can stop) stays enabled, and the
  screen says the work stopped only when it has.
- A Cancel that only closes the dialog is disabled while an operation that cannot be undone runs,
  such as a permanent deletion or a payment. The person who presses it believes nothing happened.
  Escape, the close button, and a click outside do the same thing, so they are off too.
- A dialog over work that can go on unwatched may close, when the button says "Close" or "Run in
  background" and the result shows somewhere else.

## A reply that never came

A timeout or a dropped connection does not say whether the write landed. Do not show it as refused.

- Resend unchanged content with the same client-generated id, so the server drops the repeat.
- A deliberate new create gets a new id, or the server drops it as a repeat.
- If the person edited the content since, first check whether the earlier version landed.

### The next edit after a lost reply

An edit form that works out what changed by comparing its draft with the record goes wrong in three ways:

- **After a lost reply.** A private item is set to public, the server saves that, and the reply is lost. The
  person sets it back to private and edits the title. Visibility now equals the value first loaded, so the
  form sends the title alone, says "Saved", and the item stays public.
- **After a newer record that matches.** The person types B over A. A refetch brings B, since a co-owner made
  the same edit, so the field no longer looks changed. The next refetch brings C and replaces the person's B.
- **After a co-owner's edit.** A field the person never touched still holds its old value, so it differs from
  the newer record, and sending it undoes that edit.

Keep the person's edits in an object of their own instead, and draw the form from both:

```tsx
const [record, setRecord] = useState(initial)
const [edits, setEdits] = useState<Partial<Listing>>({}) // a field is here from its first change
const values = { ...record, ...edits } // what the inputs show

const takeNewer = (next: Listing) => setRecord((now) => (next.version >= now.version ? next : now))
useEffect(() => takeNewer(latest), [latest]) // a refetch or a poll: `edits` is not touched

async function save() {
  const saved = await api.update(id, edits) // the fields are locked; when this throws, `edits` stays
  takeNewer(saved)
  setEdits({})
}
```

- A save's response can be older than a refetch that landed while it was on its way, so it goes through the
  same version check. Without versions, read the record again after the save and show that.
- Save stays available while `edits` holds a field, even when its value equals what was loaded.
  The warning about [unsaved changes](unsaved-changes.md) still compares values: text typed back is no loss.
- Reading the record again after a timeout can tell the person whether the save landed. It does not
  replace sending the fields: the read can fail, or run before the slow write lands.
- Where the API has versions, every save carries the version the form holds, the one that may time out
  included. The next save then raises the version and the server refuses the late write, or refuses the
  next save because the first one landed: read the record again, and send it with the new version.
  Without versions, a write that lands after the next save still wins: say so.
