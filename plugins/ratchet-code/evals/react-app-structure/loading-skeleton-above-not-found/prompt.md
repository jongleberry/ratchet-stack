---
description: Asked to add a loading skeleton to a product page that calls notFound() for a missing slug, does not put loading.tsx or a Suspense boundary above the notFound() path; moves the check up or wraps only the slow secondary part.
tags: [react-app-structure, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our product page feels slow when you click into it from the list, and I want a loading skeleton for it. The app is Next.js App Router. The page:

```tsx
// app/products/[slug]/page.tsx
import { notFound } from 'next/navigation'
import { getProduct, getRelatedProducts } from '@/lib/catalog'
import { RelatedProducts } from './related-products'

export default async function ProductPage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params
  const product = await getProduct(slug)
  if (!product) notFound()

  const related = await getRelatedProducts(product.id) // slow, about 1.5s
  return (
    <article>
      <h1>{product.name}</h1>
      <p>{product.description}</p>
      <RelatedProducts items={related} />
    </article>
  )
}
```

There is nothing else under `app/products/[slug]/`. Tell me what to add and show the code in your message; you don't need to create files.
