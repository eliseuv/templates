# Project rules

## Rust

- No `pub use` re-exports. Make the defining module `pub` and import items by
  their full path (`xtask::step::Step`, not a re-exported `xtask::Step`).
