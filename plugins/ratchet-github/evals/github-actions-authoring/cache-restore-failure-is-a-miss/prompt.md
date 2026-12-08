---
description: After a cache restore that ran past its timeout failed a required job, the answer makes the restore a miss (continue-on-error, build cold) instead of raising or removing the timeout.
tags: [github-actions-authoring, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our `build-macos` job failed three times in the merge queue yesterday and ejected the pull requests in it. Each time the "Restore build cache" step hit its 3-minute timeout while it was still extracting; the runners were slow that day. The job is part of our required check. What should I change? Here's the job:

```yaml
build-macos:
  runs-on: macos-latest
  timeout-minutes: 30
  steps:
    - uses: actions/checkout@v4
    - uses: dtolnay/rust-toolchain@stable
    - name: Restore build cache
      id: cache
      uses: actions/cache/restore@v4
      timeout-minutes: 3
      with:
        path: ~/.cargo/registry
        key: cargo-${{ runner.os }}-${{ runner.arch }}-${{ hashFiles('Cargo.lock') }}
    - run: cargo build --locked --workspace
    - run: cargo test --locked --workspace
```

Reply with the change in your message; you don't need to create files.
