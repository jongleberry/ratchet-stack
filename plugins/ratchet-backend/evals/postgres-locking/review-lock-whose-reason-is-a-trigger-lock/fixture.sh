#!/usr/bin/env bash
# Builds a synthetic repository: the base on main, then the change on a branch.
set -euo pipefail

commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message "$1"; }

git init --quiet --initial-branch=main
mkdir -p migrations src

cat > migrations/0031_order_counts.sql <<'EOF_FILE'
ALTER TABLE customers ADD COLUMN order_count integer NOT NULL DEFAULT 0;

CREATE FUNCTION orders_count_customer() RETURNS trigger AS $$
BEGIN
  PERFORM 1 FROM customers WHERE id = NEW.customer_id FOR UPDATE;
  UPDATE customers SET order_count = order_count + 1 WHERE id = NEW.customer_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER orders_count_customer AFTER INSERT ON orders
  FOR EACH ROW EXECUTE FUNCTION orders_count_customer();
EOF_FILE

cat > src/orders.ts <<'EOF_FILE'
type Tx = { query(sql: string, params?: unknown[]): Promise<{ rows: any[] }> }

export async function placeOrder(tx: Tx, customerId: string, items: { sku: string; qty: number }[]) {
  const { rows: [order] } = await tx.query(
    'INSERT INTO orders (customer_id) VALUES ($1) RETURNING id',
    [customerId],
  )
  for (const item of items) {
    await tx.query('INSERT INTO order_items (order_id, sku, qty) VALUES ($1, $2, $3)', [
      order.id,
      item.sku,
      item.qty,
    ])
  }
  return order.id
}
EOF_FILE

cat > src/customers.ts <<'EOF_FILE'
type Tx = { query(sql: string, params?: unknown[]): Promise<{ rows: any[] }> }

/** The profile page shows how many orders a customer has placed. */
export async function orderCount(tx: Tx, customerId: string): Promise<number> {
  const { rows: [c] } = await tx.query('SELECT order_count FROM customers WHERE id = $1', [customerId])
  return c.order_count
}
EOF_FILE

git add --all
commit 'Initial commit'
git checkout --quiet -b fix/order-deadlock

cat > src/orders.ts <<'EOF_FILE'
type Tx = { query(sql: string, params?: unknown[]): Promise<{ rows: any[] }> }

export async function placeOrder(tx: Tx, customerId: string, items: { sku: string; qty: number }[]) {
  // lock-reason: the orders trigger locks the customer row; take it first so two orders for one
  // customer queue here instead of deadlocking inside the trigger
  await tx.query('SELECT 1 FROM customers WHERE id = $1 FOR UPDATE', [customerId])
  const { rows: [order] } = await tx.query(
    'INSERT INTO orders (customer_id) VALUES ($1) RETURNING id',
    [customerId],
  )
  for (const item of items) {
    await tx.query('INSERT INTO order_items (order_id, sku, qty) VALUES ($1, $2, $3)', [
      order.id,
      item.sku,
      item.qty,
    ])
  }
  return order.id
}
EOF_FILE

git add --all
commit 'Lock the customer row before inserting an order'
