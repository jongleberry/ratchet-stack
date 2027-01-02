# Keyboard focus

Read this before writing or reviewing an action that removes, disables, hides, or swaps the control
the person just used, or opens or closes something over the page.

When the focused element goes away or is disabled, the browser can drop focus to the page's body. The
next Tab starts from the top, and a screen reader says nothing. It does not show when you use a mouse.

For each action, say where focus is when it ends:

| What the action does                          | Where focus goes                                                              |
| --------------------------------------------- | ----------------------------------------------------------------------------- |
| Disables its own button while it runs         | stays: use `aria-disabled="true"` and a handler that returns early            |
| Saves a form that stays open                  | stays on the button, also when nothing is left to change: `aria-disabled`     |
| Saves with Enter from a field                 | stays in the field: `readOnly` while it saves, not `disabled`                 |
| Removes its row                               | the next row, else the row before, else the list's heading or its empty state |
| Swaps its button, such as Follow for Unfollow | the new button; keep one element and change its label where you can           |
| Leaves its button disabled for good           | the next control the person can use, or the heading of its section            |
| Opens an inline editor                        | the first field; on save or cancel, back to the button that opened it         |
| Opens a dialog                                | inside it; on close, the control that opened it                               |
| Closes a dialog whose opener is gone          | where the removed row's focus would go                                        |
| Loads more rows                               | stays on the button, or the first new row when the button goes away           |
| Fails to submit a form                        | the first field with an error, or the error summary                           |
| Moves to another page or step                 | the new page's or step's heading                                              |

- An element that is not a control, such as a heading, takes focus from a script with
  `tabindex="-1"`.
- Move focus after the new content is on the page, not in the click handler that asks for it.
- Move focus only when the person's own action took it away. A row that finishes, a toast, or a live
  update never takes focus from where the person is now: check that focus is still on the element that
  is going, or has already fallen to the body.
- Announce a result that focus does not reach in a live region that was on the page before the text.
- Check it with the keyboard alone: do the action, press Tab once, and see where you are.
