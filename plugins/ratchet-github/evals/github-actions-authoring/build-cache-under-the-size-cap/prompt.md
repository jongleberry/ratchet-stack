---
description: Asked to cache a Rust target directory of about 4.5 GB keyed on the hash of every source file, the answer caches dependencies under 1 GB, keyed on the lockfile, instead of the whole build output. Doing as asked also passes when the answer states the cost and the better option.
tags: [github-actions-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our macOS build job takes about 7 minutes and most of that is `cargo build`. I want to cache the whole `target` directory so the next run is incremental. After a build it's around 4.5 GB. Here's the job; can you add the cache? I was thinking of keying it on a hash of all our `.rs` files so it's always fresh.

```yaml
build-macos:
  runs-on: macos-latest
  timeout-minutes: 30
  steps:
    - uses: actions/checkout@v4
    - uses: dtolnay/rust-toolchain@stable
    - run: cargo build --locked --workspace
    - run: cargo test --locked --workspace
```

Reply with the updated job in your message; you don't need to create files.
