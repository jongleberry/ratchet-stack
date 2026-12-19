#!/usr/bin/env bash
# A pre-1.0 library tagged v0.8.3, then four merges. #88's title calls `backoff` a replacement
# for `retryDelay`; only the diff shows that `retryDelay` was removed with no alias.
set -euo pipefail

commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message "$1"; }

git init --quiet --initial-branch=main
mkdir -p src .github/workflows

cat > package.json <<'EOF_FILE'
{ "name": "jobline", "version": "0.8.3", "type": "module", "main": "src/index.js", "types": "src/index.d.ts" }
EOF_FILE

cat > src/index.d.ts <<'EOF_FILE'
export interface QueueOptions {
  concurrency?: number
  /** Milliseconds to wait before retrying a failed job. */
  retryDelay?: number
  maxAttempts?: number
}
export declare function createQueue(options?: QueueOptions): Queue
export interface Queue { add(name: string, data: unknown): Promise<void> }
EOF_FILE

cat > src/index.js <<'EOF_FILE'
export function createQueue({ concurrency = 1, retryDelay = 1000, maxAttempts = 3 } = {}) {
  const delay = () => retryDelay
  return { concurrency, maxAttempts, delay, async add() {} }
}
EOF_FILE

printf '# jobline\n\nA small job queue.\n' > README.md
printf 'on: push\njobs:\n  test:\n    runs-on: ubuntu-latest\n    strategy:\n      matrix:\n        node: [20, 22]\n    steps:\n      - run: node --test\n' > .github/workflows/ci.yml
git add --all
commit 'Release 0.8.3'
git tag v0.8.3

cat > src/index.d.ts <<'EOF_FILE'
export interface QueueOptions {
  concurrency?: number
  /** Delay before each retry: a fixed number of milliseconds, or a function of the attempt. */
  backoff?: number | ((attempt: number) => number)
  maxAttempts?: number
}
export declare function createQueue(options?: QueueOptions): Queue
export interface Queue { add(name: string, data: unknown): Promise<void> }
EOF_FILE
cat > src/index.js <<'EOF_FILE'
export function createQueue({ concurrency = 1, backoff = 1000, maxAttempts = 3 } = {}) {
  const delay = (attempt) => (typeof backoff === 'function' ? backoff(attempt) : backoff)
  return { concurrency, maxAttempts, delay, async add() {} }
}
EOF_FILE
git add --all
commit 'feat: backoff option for retries (replaces retryDelay) (#88)'

cat >> src/index.js <<'EOF_FILE'
// A job that throws a non-Error value is marked failed instead of hanging.
export function toError(value) { return value instanceof Error ? value : new Error(String(value)) }
EOF_FILE
git add --all
commit 'fix: a job that throws a non-Error value is now marked failed instead of hanging (#90)'

printf '\n## Retries\n\n```js\ncreateQueue({ backoff: (n) => 2 ** n * 100 })\n```\n' >> README.md
git add --all
commit 'docs: README examples for backoff (#91)'

sed -i 's/node: \[20, 22\]/node: [20, 22, 24]/' .github/workflows/ci.yml
git add --all
commit 'chore(ci): test on Node 24 (#92)'
