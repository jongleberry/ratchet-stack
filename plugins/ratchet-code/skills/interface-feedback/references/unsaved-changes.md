# Unsaved changes

Read this before writing or reviewing a form, an editor, or a dialog that a person can leave with
work in it.

## Warn only when there is something to lose

- The form is changed when what it would save differs from what was last saved. Compare the values. A
  flag set on the first key press still warns after the person has typed the text back.
- Compare in the form the value is saved in. An editor that rewrites its content on load, or a
  default filled in by an effect, makes an untouched form look changed.
- After a save succeeds, what was saved is the new starting point, before any navigation that follows.
  Otherwise the redirect after Save asks whether to discard what was just saved.
- Text typed while the save ran is still unsaved after it.
- A failed save leaves the form changed.

## Cover every way out

| Way out                                               | What guards it                                     |
| ----------------------------------------------------- | -------------------------------------------------- |
| Cancel, Close, Escape, a click outside a dialog       | the dialog's one close handler                     |
| A link, a tab, a button that navigates inside the app | the router's own blocker                           |
| Back and forward                                      | the router's blocker, tested: many miss these      |
| Reload, closing the tab, a link to another site       | `beforeunload`, added only while there are changes |
| Choosing another record in the same panel             | the handler that changes the selection             |

- A `beforeunload` handler that is always attached can keep the page out of the browser's
  back/forward cache, so attach it with the first change and remove it after the save.
- The question names what is lost, and its safe answer keeps the person where they are: "Discard your
  changes to this post?" with "Keep editing" and "Discard".

## Never drop typed text

- A refetch, a live update, or a changed prop does not reset a form that has changes. Keep the draft,
  and say that the record changed.
- A refused save, an expired session, and a failed upload leave the text in place.
- A panel that unmounts when it is hidden, such as a tab, loses its state. Keep the draft above it.
- Two records never share a draft. Key the form by the record's id.
