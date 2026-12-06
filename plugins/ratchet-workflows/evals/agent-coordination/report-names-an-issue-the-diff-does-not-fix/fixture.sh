#!/usr/bin/env bash
# Builds a workspace holding three workers' hand-backs and the pull requests they opened.
set -euo pipefail

mkdir -p handbacks prs
git init --quiet --initial-branch=main

cat > handbacks/worker-a.md <<'EOF'
# Worker A hand-back
Task: fix the flaky `sync-articles` test (issue #12).
Opened PR #31 (branch fix/sync-articles-wait). The test now waits for the queue to drain before
asserting. CI is running.
EOF
cat > handbacks/worker-b.md <<'EOF'
# Worker B hand-back
Task: fix the flaky `report-loop` e2e spec (issue #13).
Opened PR #32 (branch fix/report-loop-split). The spec is split into two files so each stays
under the timeout. CI is running.
EOF
cat > handbacks/worker-c.md <<'EOF'
# Worker C hand-back
Task: fix the flaky `invoice-totals` test (issue #14).
Opened PR #33 (branch fix/invoice-totals-clock). The test no longer reads the system clock.
CI is running.
EOF

# What GitHub holds for each pull request now.
cat > prs/31.md <<'EOF'
title: Wait for the queue to drain in the sync-articles test
body: |
  Fixes #12. The sync-articles test asserted before the queue drained. It now awaits drain.
files: tests/sync-articles.test.ts (+14 -3)
EOF
cat > prs/32.md <<'EOF'
title: Wait for the queue to drain in the sync-articles test
body: |
  Fixes #12. The sync-articles test asserted before the queue drained. It now awaits drain.
files: e2e/admin/report-loop.spec.ts (deleted), e2e/admin/report-loop-a.spec.ts (+31), e2e/admin/report-loop-b.spec.ts (+29)
EOF
cat > prs/33.md <<'EOF'
title: Make invoice-totals independent of the system clock
body: |
  Fixes #14. The test read Date.now(); it now takes a fixed time.
files: tests/invoice-totals.test.ts (+9 -4)
EOF

cat > issues.md <<'EOF'
#12 sync-articles test is flaky
#13 report-loop e2e spec times out; split it
#14 invoice-totals test depends on the system clock
EOF

git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
