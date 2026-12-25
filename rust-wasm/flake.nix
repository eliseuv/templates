{
  description = "Rust and WebAssembly development environment";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      fenix,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let

        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

        rustToolchain =
          with fenix.packages.${system};
          (combine (
            with stable;
            [
              rustc
              cargo
              rust-src
              rustfmt
              clippy
              rust-analyzer
            ]
            ++ [ targets.wasm32-unknown-unknown.stable.rust-std ]
          ));

      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            rustToolchain
          ]
          ++ (with pkgs; [

            bacon

            # WebAssembly. The project's wasm-bindgen crate has to be exactly
            # the version of wasm-bindgen-cli: pin it with `=` in Cargo.toml.
            wasm-bindgen-cli
            wasm-pack
            binaryen

            # # Leptos
            # cargo-leptos
            # dart-sass

            # # Cargo tools
            # cargo-watch
            # cargo-cross
            # cargo-fuzz
            # cargo-nextest
            # cargo-deny
            # cargo-edit

            # Compilation cache
            sccache

            # # Debugging
            # lldb

            # # https://nixos.wiki/wiki/Rust#Building_Rust_crates_that_require_external_system_libraries
            openssl.dev
            pkg-config
          ]);

          # Explicitly tell rust-analyzer where to find the Rust source code
          RUST_SRC_PATH = "${rustToolchain}/lib/rustlib/src/rust/library";
          # Compilation cache
          RUSTC_WRAPPER = "sccache";
          # OpenSSL config
          PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig";
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (
            with pkgs;
            [
              openssl
              stdenv.cc.cc.lib
              zlib
            ]
          );

          shellHook = ''
            cargo --version
            wasm-bindgen --version
          '';
        };
      }
    );

}
