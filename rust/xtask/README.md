# xtask

Local CI pipeline

| step    | runs                                                                   |
| ------- | ---------------------------------------------------------------------- |
| fmt     | `cargo fmt --all --check`                                              |
| check   | `cargo check --workspace --all-targets`                                |
| clippy  | `cargo clippy --workspace --all-targets -- -D warnings`                |
| deny    | `cargo deny check` — advisories, licenses, bans, sources (`deny.toml`) |
| machete | `cargo-machete` — unused dependencies                                  |
| test    | `cargo nextest run --workspace --no-tests=warn`                        |
| doctest | `cargo test --workspace --doc` (nextest skips doctests)                |
| doc     | `cargo doc --workspace --no-deps` with rustdoc warnings as errors      |

```sh
cargo xtask ci                 # the whole pipeline
cargo xtask ci --fail-fast     # stop at the first failure; later steps show as skipped
cargo xtask ci fmt clippy      # only the named steps, in pipeline order
cargo xtask list               # steps and their commands
```
