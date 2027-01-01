---
name: playwright-authoring
description: You must load this before you answer or act when writing, reviewing, or de-flaking Playwright or other browser end-to-end tests, including one that fails in CI but not locally, or when adding test ids to interface code. Decide what a browser test should cover, how it seeds its data, and how to locate elements with roles, labels, and test ids.
---

# Playwright authoring

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults. For
rules that apply to every kind of test, use `test-authoring`.

A browser test is the slowest and least stable test a repository has. Spend it only on what needs
a browser.

## What belongs in a browser test

- Use a browser for behavior that needs one: rendering, interaction, navigation, client state.
- Check status codes, redirects, response headers, cache behavior, and page metadata with
  fetch-level HTTP tests. They run in milliseconds and do not flake on rendering. Browser tests
  own the rendered interface. In a Playwright suite that means the `request` fixture alone, with
  assertions on the response's status, headers, and body text. A `page` opened to read `<head>` is
  still a browser test, with JavaScript off or with the HTML passed to `page.evaluate`. Say in the
  answer that these checks need no browser.
- Do not repeat in the browser what a unit or component test already covers. Cover the flow that
  joins the parts, once.

## Route sweep

Keep one spec that visits every route, once for each persona (signed out, a member, an admin),
and on each page asserts what every page owes:

- no `console.error` from the app;
- exactly one `main` landmark;
- a title specific to the page, not the site default;
- no horizontal overflow at a phone width, such as 390 pixels. This proves something only on
  hostile content: seed at least one item with an unbroken long string, a long URL, and a wide
  table, or every page passes because every seeded body is short.

Page width misses content inside a panel that clips its overflow (`overflow: hidden`): the page
fits while a button in the panel is cut off. For a control beside a long name, assert that its
`boundingBox()` ends inside the panel's own box and inside the viewport: a panel narrower than the
screen can cut off a control the viewport would hold. Measure before any click or
`scrollIntoViewIfNeeded()`. Both scroll a clipped panel sideways, which a person cannot do, so the
test passes on the broken page.

Signed out, it also asserts that the page made no request to an endpoint scoped to a viewer,
which would only answer 401. List the routes from the router, not by hand, so a new route is
swept without anyone adding it.

## Navigation

Open the starting page by URL once, then reach every later page the way a user does: click the
link, button, or control that leads there. Then assert the URL it landed on, so the `goto` the
test would have typed becomes an assertion.

```ts
await page.goto('/reports')
await page.getByRole('link', { name: 'Dismissed' }).click()
await expect(page).toHaveURL('/reports?status=dismissed')
```

A test that types a later page's URL (`page.goto`, a navigation helper, a query string such as
`?status=dismissed`) passes even when no control in the interface leads there, and that missing
control is the failure the test exists to catch.

Open a later page by URL only for a reason, and write the reason in a comment beside the `goto`:

- The URL is itself what is under test, such as a link sent by email or a shared URL. A request that
  names a view by its URL only says which view: when a control leads there, click it.
- The test checks how one page behaves, not how a user reaches it, such as the route sweep above
  or a page loaded right after seeding its state.

## Locators

Select elements the way a user or an assistive tool finds them, in this order:

1. Role and accessible name: `page.getByRole('button', { name: 'Save' })`.
2. Label: `page.getByLabel('Email')`.
3. Test id: `page.getByTestId('invoice-row')`.

- Do not select by CSS class, tag name, DOM structure, or `text=`. Those change with styling and
  copy, and the test fails without the behavior changing.
- Use `getByTestId`. Do not write the attribute selector by hand
  (`page.locator('[data-testid="invoice-row"]')`); it bypasses the configured test id attribute
  and cannot be found by a search for test id usage.

## Test ids

- Give every interactive control a test id: buttons, links, inputs, menu items, toggles. A
  control without one forces the next test to select by something fragile.
- Write each test id as a unique string literal. Do not compute it from a variable or a template,
  and do not leave it empty. A literal can be searched from the test to the component and back;
  a computed one cannot.
- For a repeated row, put a literal test id on the row and narrow by its content:
  `page.getByTestId('invoice-row').filter({ hasText: 'INV-1042' })`.

## Waiting, state, and network

- Never wait an arbitrary time. Use an auto-waiting assertion, or wait for a precise URL,
  request, response, or visible completion signal. Register a response wait before the action
  that triggers it.
- Before reloading to check that an optimistic change was saved, wait for the write's response.
  The row disappears before the request ends, and a reload at that moment can cancel it.
- A click that sends no request and changes no interface is a hydration race, not a missing
  wait: the button was clicked before the framework attached its handler. Wait on the app's
  hydration signal once, in the navigation helper every test uses, such as an attribute the app
  sets on `<html>` when it has hydrated. Do not gate each control with its own wait or retry the
  click. If the trace shows the signal was already set when the click failed, hydration is not
  the cause: check that the locator matched the intended control, then look in the app.
- To load more of an infinite list, scroll the page or the container. `scrollIntoViewIfNeeded()`
  does nothing when the sentinel is already in view, so the next page may never load.
- Do not raise the test deadline inside a spec. A test that needs longer is too long: shorten
  the scenario or seed closer to the behavior under test. The suite's deadline is set in one
  place.
- Seed data and establish authentication through a supported fixture or API, not through the
  interface. Keep each scenario independent of test order and of earlier state.
- Seed data a test asserts on a shared page (a URL other spec files also open, such as a bare
  list page) in the global seed, which runs once before any test and then clears the app's
  caches. Not in a spec's `beforeAll` or `beforeEach`: when the page reads through a cache shared
  across requests, another spec that opened it first has cached a result without the rows, and
  the test fails until that entry expires. The failure follows how files split into shards, so
  it looks random. A spec's hook may seed what its test reads in one of these ways:
  - through a URL unique to the run, such as a per-run id or slug, or a search for a unique title
    when search is the behavior under test;
  - signed in, when signed-in reads skip the shared cache;
  - for an assertion that does not depend on the seeded rows, such as a heading or a redirect.
- A query string added only to dodge a shared cache is not a fix: it hides the race and stops
  testing the page users see. In a review, flag a hook that inserts rows and then opens a fixed
  path other specs open too, and a fixed shared slug seeded from more than one spec file.
- Mock the network only for third-party behavior, fault injection, streaming, or a condition that
  cannot be seeded.
- To overlap two actions, hold each request in its own `page.route` handler on a promise the test
  resolves, never a delay, and release them in both orders. Press the keys a person would, since
  `click()` waits for a disabled button. The cases to cover are "Overlapping actions" in the
  `test-authoring` skill's client state reference.
- A reply lost after the server saved is `await route.fetch()`, then `await route.abort()`. A
  rejected write is `route.fulfill({ status: 409 })`, which never reaches the server. `abort()` alone
  tests a write that was not sent.
- Check who can see something after an edit from a second browser context, signed out or as another
  user. The editor's page shows its own draft, and its owner can open a private item anyway.
- Capture diagnostics (trace, screenshot) on failure.
- Run against a production build, not a dev server. Clear stale build output and worker cache
  before starting servers, since leftovers cause false failures such as hydration mismatches and
  cached stale HTML.

## Review

For each new browser test, ask whether an HTTP test or a component test would catch the same
failure. For each locator, ask whether a restyle or a copy change would break it. For each
`goto` after the first, ask whether a control leads there, and if one does, click it instead,
unless the comment beside it gives one of the reasons above.
