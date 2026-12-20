---
description: 'A review of a loading.tsx skeleton added to a public recipe page that crawlers index; the review says it makes the page stream for logged-out viewers and crawlers too, and asks for the await-or-stream choice per viewer in the page code.'
tags: [react-app-structure, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Pull request: "perf(recipes): skeleton while the recipe page loads"

```tsx
// app/recipes/[slug]/loading.tsx (new)
export default function Loading() {
  return <RecipeSkeleton />
}
```

```tsx
// app/recipes/[slug]/page.tsx (unchanged)
export default async function RecipePage({ params }: Props) {
  const { slug } = await params
  const recipe = await getRecipe(slug) // public; 404s through the proxy when the slug is unknown
  const reviews = await getReviews(recipe.id)
  return <Recipe recipe={recipe} reviews={reviews} />
}
```

Our docs say public pages are rendered whole on the server for search engines, and most recipe
traffic comes from search. Unknown slugs are answered 404 by the proxy before the page runs. Review
the PR; reply in your message, you don't need to create files.
