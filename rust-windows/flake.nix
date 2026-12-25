{
  description = "Rust development environment, cross-compiling to Windows and running under Wine";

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
    flake-utils.lib.eachSystem [ "x86_64-linux" ] (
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
            ++ [ targets.x86_64-pc-windows-gnu.stable.rust-std ]
          ));

        mingwCc = pkgs.pkgsCross.mingw-msvcrt-x86_64.stdenv.cc;

        # Wine reserves the memory right below the initial stack, which holds
        # the environment: with a dev shell's ~60 KB of it, every Windows binary
        # segfaults at startup. So only what is listed here is passed on; add
        # what the program itself reads.
        wineRunner = pkgs.writeShellScriptBin "wine-runner" ''
          forward=(
            WINEPREFIX WINEPATH WINEARCH WINEDLLPATH WINEDLLOVERRIDES WINEDEBUG WINESERVER
            FONTCONFIG_FILE DISPLAY XAUTHORITY
            HOME USER LOGNAME PATH TMPDIR TERM LANG
            RUST_LOG RUST_BACKTRACE RUST_TEST_THREADS RUST_TEST_NOCAPTURE
          )
          env_args=()
          for name in "''${forward[@]}"; do
            if [[ -n ''${!name+set} ]]; then
              env_args+=("$name=''${!name}")
            fi
          done
          exec env -i "''${env_args[@]}" ${pkgs.wineWow64Packages.stable}/bin/wine "$@"
        '';

        # Only target-scoped variables, so host builds stay native and only
        # `--target x86_64-pc-windows-gnu` cross-compiles. mingw is referenced
        # by path rather than added to the shell's inputs, whose setup hooks
        # would leak its linker flags into host builds.
        windowsCrossEnv = {
          CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER = "${mingwCc}/bin/x86_64-w64-mingw32-gcc";
          CARGO_TARGET_X86_64_PC_WINDOWS_GNU_RUSTFLAGS = "-L native=${pkgs.pkgsCross.mingw-msvcrt-x86_64.windows.pthreads}/lib";
          CARGO_TARGET_X86_64_PC_WINDOWS_GNU_RUNNER = "${wineRunner}/bin/wine-runner";
          CC_x86_64_pc_windows_gnu = "${mingwCc}/bin/x86_64-w64-mingw32-gcc";
          CXX_x86_64_pc_windows_gnu = "${mingwCc}/bin/x86_64-w64-mingw32-g++";
          AR_x86_64_pc_windows_gnu = "${mingwCc}/bin/x86_64-w64-mingw32-ar";
          WINEDEBUG = "-all";
          # No prompts to install Mono and Gecko
          WINEDLLOVERRIDES = "mscoree,mshtml=";
          # Without this Wine reads the host's /etc/fonts, written for another
          # fontconfig version, and warns on every run.
          FONTCONFIG_FILE = pkgs.runCommand "wine-fonts.conf" { } ''
            sed '\|/etc/fonts/conf.d|d' ${
              pkgs.makeFontsConf { fontDirectories = [ pkgs.dejavu_fonts ]; }
            } > $out
          '';
        };

      in
      {
        devShells.default = pkgs.mkShell (
          windowsCrossEnv
          // {
            buildInputs = [
              rustToolchain
            ]
            ++ (with pkgs; [

              bacon

              # Windows: dlltool for raw-dylib imports (unwrapped, so no setup
              # hooks), Wine, and a display for programs that need one
              mingwCc.bintools.bintools
              wineWow64Packages.stable
              xvfb-run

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
            '';
          }
        );
      }
    );

}
