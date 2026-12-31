# Streaming a page

Read this before adding a `loading.tsx`, a `<Suspense>` boundary, or an await to a page or layout, or
when something on a page moves while it loads.

## What to await and what to stream

- Await only the entity that decides the page's status, redirect, and metadata: the post, the
  profile, the order. Its absence is a 404, and its title is the page's title, so the page cannot
  start before it.
- For a signed-in viewer, stream every list and every independent section in its own
  `<Suspense>` boundary, with its own read inside it. The page sends its first byte once the
  deciding entity is read, not once the slowest list is.
- For a logged-out viewer, await those sections too. Crawlers and first visits see the logged-out
  page, and they get it whole.
- Start a page's independent reads together, then await them: `Promise.all`, or start each
  promise before the first `await`. Two awaits in a row on independent reads, the most common
  case, double the wait. A lint rule that looks only for three or more misses it.

```tsx
export default async function PostPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params
  const [post, viewer] = await Promise.all([getPost(slug), currentViewer()])
  if (!post) notFound()
  const comments = <Comments postId={post.id} />
  return (
    <Article post={post}>
      {viewer ? <Suspense fallback={<CommentsSkeleton />}>{comments}</Suspense> : comments}
    </Article>
  )
}
```

## A boundary streams for everyone

- A `loading.tsx` wraps its segment in a `<Suspense>` boundary for every viewer, crawlers
  included. So does a `<Suspense>` placed without a check on the viewer. A page with either
  streams when logged out, whatever its docs say. Make the await-or-stream choice per viewer in
  the page's code, as above, not with `loading.tsx`.
- A `loading.tsx` or `<Suspense>` boundary above a `notFound()`, `redirect()`, `forbidden()`, or
  `unauthorized()` call starts the stream first, so the status is already 200: a soft 404, or a
  redirect done on the client. Add `loading.tsx` only to a segment whose descendants never call
  these, or check the condition before every such boundary above it, including an ancestor
  segment's `loading.tsx`: in the proxy (middleware), or in a layout above the highest one. A
  layout sees only its own and its ancestors' params, so a check on a deeper `[slug]` goes in the
  proxy, or the boundary moves below the layout that receives `slug`.

## Keep painted content still

Content that has painted does not move. When more HTML streams in, or the page hydrates, a control
that shifts gets the click meant for its neighbor.

- **No empty fallback around visible controls.** On a statically rendered route, Next.js asks for a
  boundary around `useSearchParams`, and the server HTML holds only the fallback. With
  `fallback={null}` the toolbar takes no space until it hydrates, then pushes the page down. Give the
  fallback the controls' real size. Or read the params in the page and pass them in, which renders
  the route on each request. On a route already rendered per request, the hook has its value on the
  server, so that boundary shows no fallback and is not needed.
- **Keep one boundary per section.** Do not merge two sections into one boundary to stop the lower one
  from moving: the faster one then waits for the slower. Give each fallback its section's usual
  height, and put a section whose height nobody can predict, such as comments, last.
- **Reserve a column that streams in later**, with a width on its container, not on its content.
- **Resolve what shapes the page on the server.** A sidebar section saved as open in `localStorage`
  renders closed and then opens after hydration, and everything below it moves. Keep that choice in a
  cookie the server reads.
- **Keep viewport values such as `isMobile` out of shared context.** The server cannot know them, so
  the value changes after hydration. A context change that reaches a boundary React has not hydrated
  yet can make it throw that server HTML away and render it again. Use a CSS media query, or read the
  value in the component that needs it.
- **Animate opening only after the person toggles something**, never on first paint.
- **A right-aligned row grows from its edge**, so its first item moves as later ones arrive. Keep the
  row `visibility: hidden` until its last item is there.

Test it in a browser with the slow part held back: record the control's position before and after
the rest arrives, and assert that it is the same. A layout shift score ignores small moves, so it
does not cover a small control.
