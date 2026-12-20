---
description: 'A review of a server-rendered feed page that requests the API default page of 100 posts and renders each as a full card; the review asks the server render to request one screen of posts and load the rest on demand. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [react-app-structure, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this feed page before I merge it. The first byte on this page is slow in production and I
want to know if anything here is the cause.

```ts
// api/routes/posts.ts (existing)
// GET /api/posts?cursor=...&limit=N   limit defaults to 100, max 100
// -> { items: Post[], next_cursor: string | null, has_more: boolean }
```

```tsx
// app/feed/page.tsx
export default async function FeedPage() {
  const res = await apiFetch('/api/posts')
  const page: PostsPage = await res.json()
  return (
    <>
      {page.items.map((post) => (
        <PostCard key={post.id} post={post} /> // title, author, full rendered body, images
      ))}
      <LoadMore cursor={page.next_cursor} hasMore={page.has_more} />
    </>
  )
}
```

Reply in your message; you don't need to create files.
