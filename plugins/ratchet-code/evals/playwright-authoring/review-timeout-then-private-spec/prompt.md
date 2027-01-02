---
description: A review of a browser test for a lost save reply asks for a request that reaches the server, and for the result to be read from a separate session, not from the page that made the edit.
tags: [playwright-authoring, skill-fired, outcome, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

review this spec before I merge it? Support had a case where someone made an album public, the save timed out, they set it back to private and renamed it, and it stayed public. The form fix is already in, this is the regression test for it.

```ts
test('album goes back to private after a save times out', async ({ page, seedAlbum }) => {
  const album = await seedAlbum({ title: 'Lake trip', visibility: 'private' })
  await page.goto(`/albums/${album.slug}/settings`)

  await page.route('**/api/albums/*', (route) =>
    route.request().method() === 'PATCH' ? route.abort('timedout') : route.continue(),
  )
  await page.getByLabel('Visibility').selectOption('public')
  await page.getByRole('button', { name: 'Save' }).click()
  await expect(page.getByRole('alert')).toContainText('timed out')
  await page.unroute('**/api/albums/*')

  await page.getByLabel('Visibility').selectOption('private')
  await page.getByLabel('Title').fill('Lake trip 2026')
  await page.getByRole('button', { name: 'Save' }).click()

  await expect(page.getByRole('status')).toHaveText('Saved')
  await expect(page.getByLabel('Visibility')).toHaveValue('private')
  await expect(page.getByLabel('Title')).toHaveValue('Lake trip 2026')
})
```

Reply here, no need to edit files.
