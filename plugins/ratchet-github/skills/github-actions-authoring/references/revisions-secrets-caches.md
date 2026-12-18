# Revisions, secrets, caches, and artifacts

Read this when a workflow compares commits, calls a reusable workflow, caches or uploads
anything, or runs `gh api` or `git` in a step.

## Comparing commits

- For the files a pull request changed, compare from the merge base: `git diff base...head`
  (three dots), with enough history fetched to find it. A two-dot diff of the base SHA and the
  head SHA also lists what landed on the base branch after the pull request branched.
- On the default checkout, which is the temporary merge commit, `git diff HEAD^1 HEAD` gives the
  same files. Take the parent from the commit, not `github.event.pull_request.base.sha` paired
  with `github.sha`: the event's base SHA and the merge commit are computed at different times,
  and the pair means something else on any other event.
- The default checkout fetches one commit. Fetch the commits the diff names, or it fails or
  compares the wrong thing.
- A merge queue run has its own range. Resolve it in a step that runs only on `merge_group`, and
  feed every path filter in the job from that step's outputs, so two filters cannot disagree
  about what changed.
- When a trigger has a `paths` list, list every script the workflow runs. A change to a script
  the list leaves out never runs the workflow that uses it.

## Reusable workflows and secrets

- Pass secrets to a reusable workflow by name, never `secrets: inherit`. Inherit hands the callee
  every secret the caller can read, and the review of the caller no longer shows which ones.
- The callee declares each secret under `on.workflow_call.secrets`. Pass every one it marks
  required, and none it does not declare.
- Install dependencies before the first step that holds a credential, keep secrets out of
  job-level `env`, and check out with `persist-credentials: false`. An install runs third-party
  scripts; they can read a secret in the job's environment and the token checkout leaves in the
  Git configuration. Give the token only to the later step that pushes.
- A step that commits or pushes runs `git -c core.hooksPath=/dev/null`. A hook checked into the
  tree would otherwise run with the job's token.

## Caches

A repository's caches share one budget, 10 GB by default. When the total passes it, GitHub
evicts the least recently used entries across the whole repository, so one large cache pushes
out the others. A cache is worth keeping only when it is small and saves time.

- Keep each cache entry at or under 1 GB. A larger entry costs more to download and extract than
  it saves in most jobs, and it crowds the others out of the budget. An entry over the cap needs
  a measured reason in a comment on its step (the cold and warm timings below); otherwise split
  it or drop it.
- Keep the total of all entries under about half the budget, so ordinary churn does not evict a
  cache that is in use. List each cache and its expected size where the repository documents CI.
- Measure before adding or keeping a build-output cache. On the same runner type, compare a cold
  build with a warm one (restore time plus build time) and record both in the pull request. Drop
  the cache when the warm path is not clearly faster.
- A restore failure is a cache miss, never a job failure. Give the restore step a
  `timeout-minutes` and `continue-on-error: true`. When its `cache-matched-key` output is empty,
  delete the cached path before building, then build without the cache: a restore stopped
  mid-extract leaves a partial directory. Check the output, not the step's `outcome`. The restore
  action catches an extraction error, logs it, and ends the step as a successful miss, so only a
  timeout shows in `outcome`, and both leave the output empty. A slow or failed restore must not
  fail a required check or eject a pull request from a merge queue.
- Cache inputs, not outputs that churn. Key on what changes rarely: the hash of the lockfile, the
  toolchain, and `runner.os` and `runner.arch`. Cache dependencies: package stores, registry
  sources, and compiled third-party dependencies. Do not key a large cache on a hash of the
  project's own sources; every push then saves a new full entry.
- Set no `restore-keys` for a cache of binaries. A fallback key restores binaries built for
  another lockfile, such as a browser the installed test runner cannot drive. A dependency or
  build cache may fall back, if the save step below prunes what the fallback carried in.
- Save only on the default branch, and only on a miss. Use `actions/cache/restore` everywhere
  and `actions/cache/save` on the default branch when the restore missed. A pull request or
  merge queue run reads the default branch's caches, but an entry it saves is scoped to its own
  ref, so it spends budget nobody else reuses. Save at most one entry per key family and platform.
  A setup action's built-in store cache (`setup-node` with `cache:`) saves on any ref by itself;
  keep it only while its entry is small, and use the split restore and save steps for anything
  larger.
- Do not compress a cache path yourself. `actions/cache` already packs each entry with zstd (as
  of 2026-12), so a pre-compressed path pays for a second pass and gains little; add one only
  when a measurement shows it pays.
- Before saving, prune what the build no longer uses, such as stale artifacts a fallback key
  carried in, and print the size being saved, so growth shows in the log.
- Check the cap and the budget on a schedule: list every page of the repository's caches
  (`gh api --paginate repos/{owner}/{repo}/actions/caches`; one page holds 30), and fail or open
  an issue when an entry passes 1 GB or the total passes half the budget. At the full budget
  GitHub has already evicted entries, so a check set there fires too late.
- A step that downloads a large tool, such as a browser install, follows a cache step for its
  directory.
- Decide in one place whether the package manager's store is cached. Where the setup action is
  told not to cache it, no workflow turns that cache on beside it.
- Read the runtime version from the repository's version file, not an inline version, so
  workflows and local development cannot drift.
- Pin a service or container image by digest (`name:tag@sha256:...`), and use the same reference
  in every workflow. A tag moves, and two workflows on different digests test different
  databases.
- Set `provenance` explicitly on every image build step, off unless something reads the
  attestation. The default adds an attestation manifest, which turns a single-platform image
  into an index: its digest changes and tools that expect one manifest fail.

## Artifacts

- Every upload sets `retention-days` and an explicit `name`. An artifact a later job reads needs
  days at most; the default keeps it for months and counts against storage.
- Set `compression-level: 0` when uploading anything already compressed: a `.zst`, `.gz` or
  `.zip` archive, images, video. `actions/upload-artifact` otherwise compresses with zlib at
  level 6 (as of 2026-12), which spends CPU and upload time and saves nothing.
- Compress a large payload, over about 50 MB, with zstd before uploading it
  (`tar -cf - <dir> | zstd -T0 -<level> -o <file>.tar.zst`), then upload that file with
  `compression-level: 0`. `zstd -T0` uses every core and offers a wider range of levels than
  the action's zlib. Pick the level by measuring size against time on the real payload,
  and record both numbers in the pull request. The job that downloads it unpacks it
  (`zstd -dc <file>.tar.zst | tar -xf -`).
- Set `shell: bash` on a step that pipes `tar` into `zstd` or back. The default Linux shell runs
  `bash -e` without `pipefail`, so a failed `tar` still exits 0 when `zstd` succeeds, and a
  truncated archive is uploaded or half-unpacked. `shell: bash` adds `-o pipefail`.
- An upload that a retry may repeat sets `overwrite: true`, or the second attempt fails on the
  name. The `merge` sub-action has no such input.
- Pass a step's result to a later step as `${{ steps.<id>.outcome }}`, not as text the first
  step printed.

## Tests of workflows

Do not assert an action's exact ref (`owner/repo@v4` or a full SHA) in a test. Every dependency
update then fails the test without any behavior changing. Assert that the ref is pinned.

## `gh api` in a script

- `gh api` sends a POST as soon as any `-f` or `-F` field is present. Give `-X GET` on every read
  that passes fields, or a list call becomes a create. `gh api graphql` is the exception: it
  always posts.
- Do not build a query string by hand (`repos/o/r/pulls?state=open&per_page=100`). Unquoted in
  a shell, the `&` backgrounds the command, drops what follows, and still exits 0; an interpolated
  value can also add a parameter of its own. Pass each value as a field: `-F` for numbers and
  booleans, `-f` for strings.
