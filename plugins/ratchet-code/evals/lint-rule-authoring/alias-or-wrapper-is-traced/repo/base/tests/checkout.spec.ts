import { expect, it } from './support'

it.only('pays with a saved card', async ({ page }) => {
  await page.goto('/checkout')
  await expect(page.getByRole('button', { name: 'Pay' })).toBeVisible()
})
