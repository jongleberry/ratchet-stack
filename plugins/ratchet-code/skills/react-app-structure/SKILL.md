---
name: react-app-structure
description: You must load this before you answer or act when writing or reviewing React components, Next.js pages, layouts, route handlers, forms, navigation, server/client boundaries, data fetching, polling or auto-refresh, access checks, auth redirects, entity links, or browser configuration, including a review of a new page. Gives API calls, links, redirects, and configuration one traceable owner.
---

# React app structure

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules keep one owner for each cross-cutting concern, and keep the links between the page
and the API readable by a person or a tool without running the app.

## API calls

- Call the API with a literal URL path and a literal method. Do not build the URL from a variable
  base, a lookup table, or a helper that takes the path as data. A literal lets a search or a
  static tool answer "which pages call this endpoint" before the endpoint changes.
- Interpolate only the identifiers in the path: ``fetch(`/api/orders/${orderId}`)``.
- When the endpoints belong to a separate backend service, do not add API route handlers to the
  web app. A second place that serves the API splits auth, validation, and versioning across two
  codebases. A thin proxy the platform requires is the exception; keep logic out of it.
- Read per-row state (saved, liked, read) with one request per page of rows, including each page
  loaded later. When the answer lists only the ids that are true, an id asked about and missing
  is false, not unknown; reading it as unknown sends a request for every such row. Test it by
  counting requests on first render and on each page loaded.

## Superseded requests

Abort an in-flight request when a newer one replaces it, such as typeahead search, with an
`AbortController` aborted in the effect cleanup. Otherwise a slow earlier response can arrive
after a newer one and overwrite it with stale results.

A tab, filter, or workspace switch that refetches follows the same rule. Read
[requests and refresh](references/requests-and-refresh.md) before writing or reviewing either.

Only a read is superseded. Two mutations on different rows are independent: do not abort the first
or ignore its reply when the second starts. Hold a set of pending ids, not one `pendingId`, and let
each completion remove only its own id, after the read that follows it. With one `pendingId`, starting B unlocks
A, and A finishing unlocks B. One flag for the whole list is right when the app runs those
operations one at a time on purpose, such as a reorder. What the controls show meanwhile:
`interface-feedback`.

## Freshness

The browser makes a request because of a user action, a navigation, a server push, or the tab
becoming visible, never because time passed: a 30-second poll is 120 requests an hour per idle tab.

- No timer that requests with nothing being waited for, and no unbounded loop. A wait for one result
  the user started may poll, up to an attempt cap or deadline, only while that wait is on screen. When a person
  asks outright for a refresh every N seconds, write it by the rules under "A poll the repository allows" in [freshness](references/freshness.md), and tell them the requests each open tab keeps sending and that you would refetch on tab focus and navigation instead.
- A server-side change (config, flags) reaches a browser on its next load or navigation.
- Read [freshness](references/freshness.md) before waiting on server work, syncing a setting
  across tabs, drawing a clock or countdown, or adding a poll the repository allows.

## Server and client components

- Keep a display-only section in a server component: on the client its code ships, and its data
  ships again as serialized props. Measure both when moving a section across the boundary.
- A server component reads the current user directly. A client component gets it from a client
  auth hook or context. Do not pass the user as a prop across the boundary: the serialized copy
  goes stale after sign-in or sign-out and widens what ships to the browser.
- A client component receives a view model shaped for display, not the API response envelope.
  Project the fields it renders in the server component, and keep a failed fetch (`null`) distinct
  from an empty list. Otherwise the client depends on the API's shape and every envelope field
  ships in the page payload.
- Before adding a `loading.tsx`, `<Suspense>`, or an await to a page, read [streaming](references/streaming.md):
  await only the entity that decides status; stream lists for signed-in viewers only. `loading.tsx`
  streams for crawlers too, and one above `notFound()` sends status 200: a soft 404.
- Content that has painted does not move while the page streams and hydrates, or people click the
  wrong thing. No empty fallback around visible controls: reserve their real size. No saved open or
  closed state applied after hydration: read it on the server. See
  [streaming](references/streaming.md#keep-painted-content-still).
- Load a client component only signed-in or admin viewers use with `next/dynamic` (or
  `React.lazy`), and render it only when the viewer is signed in or an admin, so the public page
  never downloads it; a check inside the component runs after the download. `ssr: false` is
  allowed only in a client component.
- Give each member of a finite set of route types its own route directory. Use a `[param]`
  segment only for values that really vary, so each page is findable by its path.

A paginated list ends only when the API's flag says so. Do not stop, or show the empty state,
because a page came back short or empty: keep a way to load more while the response reports a
next page and a cursor. `ratchet-backend:list-reads` owns the contract. A page that renders a
list on the server asks for one screen of it, not the API's default page size: a hundred full
items rendered to HTML delay the first byte for rows nobody has scrolled to.

A fetch wrapper that returns `null` maps only a 404 to `null`. Never catch everything into
`null`; every other failure reaches the error boundary, so an outage does not look like a missing
resource.

## Forms and refresh

- After a successful mutation, block another submit until the navigation or refresh that follows has
  finished, or the user can submit twice while the page is still stale. Wrap `router.push` or
  `router.refresh()` in `startTransition`, and return early from `onSubmit` while `saving || isPending`.
  Show the button busy for as long with `aria-disabled`, not `disabled`, which drops keyboard focus:
  see [interface-feedback](../interface-feedback/SKILL.md).
- Before writing or reviewing `router.refresh()` with client state, or `use()`, read
  [requests and refresh](references/requests-and-refresh.md): a refresh does not recreate a promise
  held in client state.

## Components

- With React Compiler, do not add `useCallback`, `useMemo`, or `memo` only for referential
  stability. Keep a value that only event handlers read in `useRef`, so it never re-renders.
- Do not compute a branch with an immediately invoked function inside JSX. Extract a component or
  a helper: it has a name, can be tested, and keeps the render readable.
- Serve an image URL a user supplied through an image proxy the app controls, never directly,
  and give dates, numbers, and user-written text an explicit locale or `lang`. Read
  [locale and user content](references/locale-and-user-content.md) before either.
- A navigation destination is a link, including inside a dropdown menu; only an action is a
  button. A link opens in a new tab, shows its target, and is followed by crawlers.

## Page layout

The root layout owns the landmarks (`header`, one `main`, `footer`). One shared page component
owns the page container: the heading, the breadcrumb, and the width. A page renders only its
content inside it. Do not give a page its own centered shell, such as
`<main className="mx-auto max-w-3xl">`: each copy drifts, pages stop lining up, and a second
`main` breaks landmark navigation for screen readers.

The actions a page shows, how it renders an error, and a submit's checks: `interface-feedback`.

## Auth redirects

Decide where signed-out users go in one place: the layout or the middleware that wraps the
protected section. Do not repeat the check and redirect in each page. A page added later is then
protected by where it sits, not by remembering to copy the check.

A page's access check and the API it reads use the same rule from one owner: a permission field
the API returns, or one shared function both call. A layout that redirects a role the API allows
hides a page that works, and one that admits a role the API refuses shows a page that only errors.

## Links

Build the URL for an entity (a user, an order, a document) through one shared helper per entity.
Do not assemble it from string pieces at the call site. When the route changes, one helper
changes, and no link is left behind.

An in-app link targets the final URL. A redirect serves only typed, shared, or old URLs: a link
to a route whose page redirects costs two navigations a click and can flash an empty page. When
the final URL depends on server data, such as a default tab, the API returns it on the payload
the list already loads, computed for the whole page at once, and the helper uses it.

## Configuration

Load browser-side configuration at runtime, from the server response or a config endpoint. Do
not bake it into the bundle at build time. One build can then be promoted through every
environment, and a configuration change does not need a rebuild.
