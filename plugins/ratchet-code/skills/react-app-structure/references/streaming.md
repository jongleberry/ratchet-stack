# Streaming a page

Read this before adding a `loading.tsx`, a `<Suspense>` boundary, or an await to a page or layout.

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
