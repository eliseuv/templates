# Project rules

## Rust

- No `pub use` re-exports. Make the defining module `pub` and import items by
  their full path (`xtask::step::Step`, not a re-exported `xtask::Step`).
- Executables go in `src/bin/<name>.rs`, never `src/main.rs`.
- A module with submodules lives in `<module>/mod.rs`, not `<module>.rs`
  beside a `<module>/` directory.
- Dependencies shared between crates are declared once in the root
  `[workspace.dependencies]` and referenced from crates with
  `workspace = true`. Crate-specific features go on the crate's entry
  (`polars = { workspace = true, features = ["lazy"] }`).
