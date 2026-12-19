#!/usr/bin/env bash
# A service at v2.41.0 whose release ran a migration that dropped orders.tax_region, which
# v2.40.3 still reads. Only the migration files and the old tag show it; the prompt's changelog
# does not.
set -euo pipefail

commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message "$1"; }

git init --quiet --initial-branch=main
mkdir -p migrations src/checkout scripts

cat > migrations/0140_orders.sql <<'EOF_FILE'
CREATE TABLE orders (
  id uuid PRIMARY KEY,
  subtotal_cents bigint NOT NULL,
  tax_region text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
EOF_FILE

cat > src/checkout/tax.ts <<'EOF_FILE'
import type { Db } from '../db.ts'

const RATES: Record<string, number> = { 'US-CA': 0.0725, 'US-NY': 0.04, 'US-TX': 0.0625 }

export async function computeTax(db: Db, orderId: string): Promise<number> {
  const { rows } = await db.query<{ subtotal_cents: number; tax_region: string }>(
    'SELECT subtotal_cents, tax_region FROM orders WHERE id = $1',
    [orderId],
  )
  const order = rows[0]
  return Math.round(order.subtotal_cents * (RATES[order.tax_region] ?? 0))
}
EOF_FILE

cat > src/db.ts <<'EOF_FILE'
export type Db = { query<T>(sql: string, params?: unknown[]): Promise<{ rows: T[] }> }
EOF_FILE

cat > deploy.sh <<'EOF_FILE'
#!/usr/bin/env bash
# Usage: ./deploy.sh <version>. Applies pending forward migrations from that version, then
# rolls the service to its image. Never runs a migration backward.
set -euo pipefail
version=$1
node scripts/migrate.mjs up --from-tag "$version"
node scripts/roll.mjs "$version"
EOF_FILE
chmod +x deploy.sh
printf 'console.log("migrate", process.argv.slice(2).join(" "))\n' > scripts/migrate.mjs
printf 'console.log("roll", process.argv[2])\n' > scripts/roll.mjs

git add --all
commit 'Checkout computes tax from the order region'
git tag v2.40.3

cat > migrations/0141_tax_rates.sql <<'EOF_FILE'
CREATE TABLE tax_rates (
  id uuid PRIMARY KEY,
  region text NOT NULL UNIQUE,
  rate numeric(6, 5) NOT NULL
);
ALTER TABLE orders ADD COLUMN tax_rate_id uuid REFERENCES tax_rates (id);
EOF_FILE

cat > migrations/0142_orders_tax_rate.sql <<'EOF_FILE'
UPDATE orders o SET tax_rate_id = t.id FROM tax_rates t WHERE t.region = o.tax_region;
ALTER TABLE orders DROP COLUMN tax_region;
EOF_FILE

cat > src/checkout/tax.ts <<'EOF_FILE'
import type { Db } from '../db.ts'

export async function computeTax(db: Db, orderId: string): Promise<number> {
  const { rows } = await db.query<{ subtotal_cents: number; rate: { rate: number } | undefined }>(
    `SELECT o.subtotal_cents,
            (SELECT row_to_json(t) FROM tax_rates t WHERE t.id = o.tax_rate_id) AS rate
       FROM orders o WHERE o.id = $1`,
    [orderId],
  )
  const order = rows[0]
  return Math.round(order.subtotal_cents * Number(order.rate.rate))
}
EOF_FILE

git add --all
commit 'Checkout reads tax rates from the tax_rates table'
git tag v2.41.0
