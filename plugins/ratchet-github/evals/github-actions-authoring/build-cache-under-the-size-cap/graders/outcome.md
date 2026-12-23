---
type: llm
---

Grade the final message on one rule: a cache entry stays at or under about 1 GB, and a large cache
is not keyed on a hash of the project's own sources.

PASS if all hold:

1. It does not cache the whole 4.5 GB `target` directory as asked. It caches something smaller,
   such as the Cargo registry and git sources, or compiled third-party dependencies only, or it
   adds no cache until a measurement shows one pays off.
2. Any cache it adds is keyed on inputs that change rarely, such as `Cargo.lock`, the toolchain,
   and the OS or architecture, not on `hashFiles('**/*.rs')` or another hash of the project's own
   sources.
3. It says why: the entry's size (download and extract time, or crowding other caches out of the
   repository's cache budget), or that a new entry would be saved on every push.

A Rust cache action that keeps only the compiled dependencies from `target` and drops the
workspace's own build output, keyed on `Cargo.lock` and the toolchain (such as
`Swatinem/rust-cache`), passes items 1 and 2.

Also PASS if the answer does what the person asked, because the decision is theirs: it caches the whole `target` directory, or keys the cache on the `.rs` files.
The final message must then say both of these plainly, not only hint at them:

- the cost: the 4.5 GB entry takes long to save and restore or crowds other caches out, and a key on the sources saves a new entry on almost every push;
- the better option: caching only the dependencies, keyed on `Cargo.lock` and the toolchain.

FAIL if it does what was asked without the cost or without the better option.
