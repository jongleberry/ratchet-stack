# Client state

Test lists for state a client holds between requests. Each item is a contract with its own test,
at the lowest layer that shows it (a hook or store test, not a browser test, unless the contract
is the rendering).

## Paginated lists

- First page: the request carries no cursor and the rows render.
- Cursor forwarding: the next request sends the cursor the previous response returned, not one
  the test invented.
- Load more appends to the rows already shown, in order, and does not replace them.
- Duplicate in-flight guard: a second load-more while one is pending sends no second request.
- Cancellation: leaving the list, or changing its filter, aborts the pending request, and its
  late response does not render.
- Failure keeps the rows already rendered and offers a retry.

The end of the list, and when to stop offering more, follow `ratchet-backend:list-reads`; test
the flag it defines and do not restate it here.

## Optimistic actions

- Success: the UI changes at once, and the server's response settles it.
- Rollback: a failure restores the previous state and tells the person.
- Stale responses: a response for an earlier action does not overwrite a newer one.
- The control is disabled while the request is in flight.

## Overlapping actions

For a list whose rows each have an action. Give each request its own gate, a promise the test
settles, so the test chooses the order. A delay only makes one order likely.

```ts
const gates = { a: Promise.withResolvers<Response>(), b: Promise.withResolvers<Response>() }
api.approve.mockImplementation((id: 'a' | 'b') => gates[id].promise)
```

Start A, then start B while A is held. Then, each as its own test:

- A finishes first: B is still busy. B finishes first: A is still busy. Test both orders; a shared
  pending id can pass one of them.
- A fails: A shows its error and B is still busy.
- Pressing a busy row's action again sends no request. Count the requests after both have settled.
- Keyboard focus stays in the row the person is on when the other row finishes.
- A refused write (409) whose refetch has its own gate: with the refusal delivered and the refetch
  held, the stale action is still unavailable; releasing the refetch draws the new state.
- A reply lost after the server committed is not the same test as a rejected write. In the first the
  record has changed, so the client must find that out and not offer a plain retry. In the second it
  has not, and the action comes back.

When the list runs one operation at a time on purpose, test that instead: while A is held, B is
unavailable and sends nothing.

## The edit after a lost reply

A form that compares its draft with the values it loaded can leave out a correction. Use a fake server
that keeps the record, so that it can store a write and still fail the reply, and assert on its
record, not on the form: the form shows the draft whether or not it was sent.

- Store a change and lose its reply, set the field back, edit another field, and save. The server's
  record has both the old value and the new edit.
- Change a field of the record that the form did not touch before the retry. It is still there after.
  Do the same before an ordinary save, then save a second edit: the save's response holds the new value.
- When the form reads the record after the lost reply, give that read its own gate. While it is held,
  the form does not say saved or failed. When it fails, its retry sends only the read, and the draft is
  intact.
- Refuse the same write instead: the record never changed, and the action comes back.
- For a create, send the same content again and count one record. Then start a new one on purpose,
  with the same content, and count two.

## Streaming

- Partial chunks: a message split across chunk boundaries renders once, whole.
- Terminal errors: an error mid-stream ends the stream in a visible error state, keeping what
  arrived.
- Cancel stops the stream and ignores chunks that arrive after it.
- Retry starts a clean stream, not an append to the failed one.
- Stale-response isolation: chunks from a superseded stream never reach the current one.

## One client matching another

Do not claim that one client (a web app, a native app) behaves like another because the API or
route tests cover both, or because a source-audit test finds the same code shape in each. Both
clients can call the same endpoint and still render, cancel, and recover differently. Require a
rendered-UI observation of that client, and an executable behavioral test for it.
