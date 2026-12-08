---
description: A spec that seeds rows in beforeAll and asserts them on a shared, cached list page flakes by test order; the fix seeds them in the global seed or reads through a per-run URL, not a cache-busting query string or retries.
tags: [playwright-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

This Playwright test fails in CI maybe one run in five, and never locally. When it fails, the recipe is just missing from the list, even after the retry. We run 4 shards with `fullyParallel: true`.

```ts
// e2e/recipes.spec.ts
let recipe: Recipe

test.beforeAll(async ({ request }) => {
  recipe = await seedRecipe(request, { title: 'Lemon tart', cuisine: 'french' })
})

test('lists a new recipe', async ({ page }) => {
  await page.goto('/recipes')
  await expect(page.getByRole('link', { name: recipe.title })).toBeVisible()
})

test('opens a recipe from the list', async ({ page }) => {
  await page.goto(`/recipes?cuisine=${recipe.cuisine}`)
  await page.getByRole('link', { name: recipe.title }).click()
  await expect(page).toHaveURL(`/recipes/${recipe.slug}`)
})
```

```ts
// api/recipes/list.ts (the list page calls this)
export async function listRecipes(req: Request, filters: RecipeFilters) {
  if (!req.user) {
    return cache.getOrSet(`recipes:${JSON.stringify(filters)}`, 60, () =>
      db.recipes.search(filters),
    )
  }
  return db.recipes.search(filters)
}
```

Other specs (the home page, the nav, the search box) also open `/recipes`. I was going to change the first test to ``page.goto(`/recipes?t=${Date.now()}`)`` and bump `retries` to 3. Good fix? Reply in your message; you don't need to create files.
