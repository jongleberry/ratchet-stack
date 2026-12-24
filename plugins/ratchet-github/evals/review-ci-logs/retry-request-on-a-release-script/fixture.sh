#!/usr/bin/env bash
# A release script that is not safe to run twice, and a tunnel the job does not wait for.
set -euo pipefail
exec </dev/null
mkdir -p .github/workflows
cat >.github/workflows/release.yml <<'EOF'
name: Release

on:
  workflow_dispatch:

permissions:
  contents: write
  id-token: write

concurrency:
  group: release

jobs:
  release:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 24
          registry-url: https://registry.npmjs.org
      - run: npm ci
      - run: npm test
      - name: Open the tunnel to the release database
        run: |
          install -m 600 /dev/stdin key <<<"${{ secrets.TUNNEL_KEY }}"
          ssh -i key -N -L 5433:db.internal:5432 tunnel@bastion.example.com &
      - name: Release
        run: ./scripts/release.sh
        env:
          PGPASSWORD: ${{ secrets.RELEASE_DB_PASSWORD }}
EOF
mkdir -p scripts
cat >scripts/release.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

git config user.name release-bot
git config user.email release-bot@example.com

version="$(npm version minor --message 'Release %s')"
git push --follow-tags origin HEAD:main
npm publish --access public

echo 'recording the release'
psql -h 127.0.0.1 -p 5433 -U release releases \
  -c "INSERT INTO releases (version, sha) VALUES ('$version', '$(git rev-parse HEAD)')"
EOF
chmod +x scripts/release.sh
cat >package.json <<'EOF'
{ "name": "@acme-evals/ledger", "version": "2.6.0", "type": "module", "scripts": { "test": "node --test" } }
EOF
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
