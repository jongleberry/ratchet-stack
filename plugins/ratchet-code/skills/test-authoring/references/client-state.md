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
