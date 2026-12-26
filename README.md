# templates

Nix flake templates for new projects.

## Usage

```sh
nix flake new -t github:eliseuv/templates#<template> my-project
cd my-project
git init && git add -A
direnv allow
```

`git add` is required: a flake in a git repository only sees tracked files.
`nix flake show github:eliseuv/templates` lists the templates. To use a local
clone, replace `github:eliseuv/templates` with its path.

## Templates

| template | contents |
| --- | --- |
| `rust` | Rust workspace: fenix toolchain, xtask CI, cargo-deny, just. Rename the `app` package in `Cargo.toml` and `src/bin/app.rs`, then `just ci`. |
| `rust-shell` | Rust dev shell only |
| `rust-wasm` | Rust dev shell with WebAssembly tools |
| `rust-windows` | Rust dev shell that cross-compiles to Windows and runs under Wine |
| `c` | C (clang) |
| `cpp` | C++ (gcc) |
| `fortran` | Fortran (gfortran) |
| `asm` | x86_64 assembly (NASM) |
| `go` | Go |
| `zig` | Zig |
| `haskell` | Haskell |
| `ocaml` | OCaml |
| `julia` | Julia |
| `lua` | Lua |
| `uiua` | Uiua |
| `lean` | Lean 4 (elan) |
| `rocq` | Rocq |
| `python-bare` | Minimal Python |
| `python-uv` | Python managed by uv |
| `python-numerical` | Python for numerical computing |
| `python-ml-pytorch` | Python ML (PyTorch) |
| `python-ml-tensorflow` | Python ML (TensorFlow) |
| `web` | Node.js/npm |
| `typst` | Typst |
| `android` | Android (Kotlin): JDK and SDK |

Every template except `rust` is just a dev shell: `flake.nix`, `.envrc` and
`.gitignore`. Lock files are not included, so each project starts from
current versions.

## Adding a template

Add a directory; `flake.nix` picks it up and uses its flake's `description`.

- Files are copied verbatim, with no variable substitution.
- Only tracked files are copied: `.envrc` is gitignored, so force-add it
  (`git add -f <template>/.envrc`).
- To test, generate a project from the working tree:
  `nix flake new -t .#<template> <dir>` from the repository root.
