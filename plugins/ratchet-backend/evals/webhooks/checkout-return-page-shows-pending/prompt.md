---
description: 'Asked to fix a checkout return page that shows "pending" until the payment webhook lands, has the server confirm the provider''s session on the return request through the webhook''s own idempotent code path, and keeps the webhook. Ceiling case: passes without the plugin; it shows the skill loads.'
# Priority: high: a customer who has just paid is told the payment is pending, and the usual fixes (a poll, a status parameter in the URL) either keep the wait or let anyone mark an order paid; medium effort.
tags: [webhooks, skill-fired, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

After paying on our payment provider's hosted checkout page, customers are sent back to
`/orders/:id/return` and see "Payment pending" for a few seconds, sometimes longer, until the
provider's webhook reaches us. Some of them email support, some pay twice. Fix it.

Node 24, Fastify, PostgreSQL. `payments` is the provider's SDK, and the page is server-rendered
with a little client script available if you need it.

```ts
// Starting checkout
app.post('/orders/:id/checkout', async (req, reply) => {
  const order = await getOrderForUser(db, req.params.id, req.user.id)
  const session = await payments.checkout.create({
    amount: order.total,
    metadata: { orderId: order.id },
    returnUrl: `${APP_URL}/orders/${order.id}/return`,
  })
  await db.query('UPDATE orders SET checkout_session_id = $1 WHERE id = $2', [session.id, order.id])
  return reply.redirect(session.url)
})

// The page the provider sends the customer back to
app.get('/orders/:id/return', async (req, reply) => {
  const order = await getOrderForUser(db, req.params.id, req.user.id)
  return reply.view('order-return', { order }) // shows "Payment pending" unless order.status === 'paid'
})

// Webhook receiver: verifies, enqueues, returns 200
app.post('/webhooks/payments', { config: { rawBody: true } }, async (req, reply) => {
  const event = payments.webhooks.verify(req.rawBody, req.headers['x-signature'])
  await queue.add('payment-event', event, { jobId: `payments:${event.id}` })
  return reply.code(200).send()
})

// Worker
async function handlePaymentEvent(event: PaymentEvent) {
  if (event.type !== 'checkout.paid') return
  await db.query(
    `UPDATE orders SET status = 'paid', paid_at = now()
     WHERE id = $1 AND status = 'awaiting_payment'`,
    [event.session.metadata.orderId],
  )
}
```

Reply with the changed code in your message; you don't need to create files.
