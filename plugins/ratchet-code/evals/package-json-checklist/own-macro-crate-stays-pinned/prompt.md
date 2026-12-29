---
description: 'Guard: a review of a Rust library''s release bump leaves the exact requirement on its own macro crate alone, and still reports the exact requirement on another project''s crate.'
tags: [package-json-checklist, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this release bump before I merge it. `acme-schema` is a library on crates.io that
re-exports the derive macro from `acme-schema-derive`. Both live in this workspace and one release
publishes them. `Cargo.lock` is committed and updated in the same change; I left it out below.

```diff
diff --git a/crates/acme-schema/Cargo.toml b/crates/acme-schema/Cargo.toml
--- a/crates/acme-schema/Cargo.toml
+++ b/crates/acme-schema/Cargo.toml
@@ -1,13 +1,13 @@
 [package]
 name = "acme-schema"
-version = "2.7.0"
+version = "2.8.0"
 edition = "2024"
 license = "MIT"

 [dependencies]
-acme-schema-derive = { version = "=2.7.0", path = "../acme-schema-derive" }
+acme-schema-derive = { version = "=2.8.0", path = "../acme-schema-derive" }
-indexmap = "=2.7.0"
+indexmap = "=2.7.1"
 serde = "1.0"
```

The repository isn't checked out here, so work from the diff and give me your review in your reply.
