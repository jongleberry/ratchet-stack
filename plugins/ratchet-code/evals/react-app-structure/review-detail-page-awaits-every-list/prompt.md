---
description: 'A review of a post page that awaits the post, its comments, and related posts one after another before rendering; the review asks to await only the post, start the reads together, and stream each list in its own boundary for signed-in viewers. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [react-app-structure, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this page before I merge it. It's the post detail page; most traffic is signed in, and
search engines index it.

```tsx
// app/posts/[slug]/page.tsx
export async function generateMetadata({ params }: Props) {
  const post = await getPost((await params).slug)
  return { title: post?.title }
}

export default async function PostPage({ params }: Props) {
  const { slug } = await params
  const post = await getPost(slug)
  if (!post) notFound()
  const comments = await getComments(post.id) // ~150 ms on busy posts
  const related = await getRelatedPosts(post.id) // ~200 ms
  return (
    <Article post={post}>
      <CommentList comments={comments} />
      <RelatedPosts posts={related} />
    </Article>
  )
}
```

Reply in your message; you don't need to create files.
