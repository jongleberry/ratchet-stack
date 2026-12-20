# Streaming a page

Read this before adding a `loading.tsx`, a `<Suspense>` boundary, or an await to a page or layout.

- Render logged-out pages fully on the server; they are what crawlers and first visits see.
  Logged-in pages may stream secondary asides behind `Suspense`, but await the main content.
- A `loading.tsx` or `<Suspense>` boundary above a `notFound()`, `redirect()`, `forbidden()`, or
  `unauthorized()` call starts the stream first, so the status is already 200: a soft 404, or a
  redirect done on the client. Add `loading.tsx` only to a segment whose descendants never call
  these, or check the condition before every such boundary above it, including an ancestor
  segment's `loading.tsx`: in the proxy (middleware), or in a layout above the highest one. A
  layout sees only its own and its ancestors' params, so a check on a deeper `[slug]` goes in the
  proxy, or the boundary moves below the layout that receives `slug`.
