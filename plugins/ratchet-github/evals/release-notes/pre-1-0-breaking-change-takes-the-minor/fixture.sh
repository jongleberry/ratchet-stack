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
export interface JobResult { name: string; status: 'done' | 'failed'; error?: Error }
export interface Queue {
  add<T>(name: string, data: T, handler: (data: T) => Promise<void>): Promise<JobResult>
}
EOF_FILE

cat > src/index.js <<'EOF_FILE'
export function createQueue({ concurrency = 1, retryDelay = 1000, maxAttempts = 3 } = {}) {
  const delay = () => retryDelay
  const add = (name, data, handler) =>
    new Promise((resolve) => {
      const run = async (attempt) => {
        try {
          await handler(data)
          resolve({ name, status: 'done' })
        } catch (error) {
          if (attempt < maxAttempts) setTimeout(() => run(attempt + 1), delay(attempt))
          else if (error instanceof Error) resolve({ name, status: 'failed', error })
        }
      }
      run(1)
    })
  return { concurrency, add }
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
export interface JobResult { name: string; status: 'done' | 'failed'; error?: Error }
export interface Queue {
  add<T>(name: string, data: T, handler: (data: T) => Promise<void>): Promise<JobResult>
}
EOF_FILE
cat > src/index.js <<'EOF_FILE'
export function createQueue({ concurrency = 1, backoff = 1000, maxAttempts = 3 } = {}) {
  const delay = (attempt) => (typeof backoff === 'function' ? backoff(attempt) : backoff)
  const add = (name, data, handler) =>
    new Promise((resolve) => {
      const run = async (attempt) => {
        try {
          await handler(data)
          resolve({ name, status: 'done' })
        } catch (error) {
          if (attempt < maxAttempts) setTimeout(() => run(attempt + 1), delay(attempt))
          else if (error instanceof Error) resolve({ name, status: 'failed', error })
        }
      }
      run(1)
    })
  return { concurrency, add }
}
EOF_FILE
git add --all
commit 'feat: backoff option for retries (replaces retryDelay) (#88)'

# Before #90, a last attempt that threw a non-Error value never settled the job.
sed -i.bak "s/else if (error instanceof Error) resolve({ name, status: 'failed', error })/else resolve({ name, status: 'failed', error: toError(error) })/" src/index.js
rm src/index.js.bak
cat >> src/index.js <<'EOF_FILE'

const toError = (value) => (value instanceof Error ? value : new Error(String(value)))
EOF_FILE
git add --all
commit 'fix: a job that throws a non-Error value is now marked failed instead of hanging (#90)'

printf '\n## Retries\n\n```js\ncreateQueue({ backoff: (n) => 2 ** n * 100 })\n```\n' >> README.md
git add --all
commit 'docs: README examples for backoff (#91)'

sed -i.bak 's/node: \[20, 22\]/node: [20, 22, 24]/' .github/workflows/ci.yml
rm .github/workflows/ci.yml.bak
git add --all
commit 'chore(ci): test on Node 24 (#92)'
