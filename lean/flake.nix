{
  description = "Lean 4 development environment";

  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      flake-utils,
      nixpkgs,
    }@inputs:

    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {

        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [

            # Toolchain manager, providing the `lean`, `lake` and `leanc` shims.
            # Deliberately not `pkgs.lean4`: a Mathlib project pins its compiler in
            # `lean-toolchain`, and `lake exe cache get` only serves prebuilt oleans
            # for that exact version — so a store-pinned Lean would mean compiling
            # Mathlib from source on every bump. elan resolves the pin instead.
            elan

            # Repoints the ELF interpreter of elan's downloaded toolchains; see
            # shellHook below — nixpkgs' elan package only patches the elan
            # binary itself, not what it downloads at runtime.
            patchelf

            # `lake` resolves dependencies over git; the Mathlib cache over https
            git
            curl

          ];

          shellHook = ''
            # Set here rather than as a derivation attribute: `nix develop` keeps
            # SSL_CERT_FILE out of the shell env on purpose, since inside the build
            # sandbox it points at a dummy. elan's downloads need a real CA bundle.
            export SSL_CERT_FILE="''${SSL_CERT_FILE:-${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt}"

            # elan's downloaded toolchains are prebuilt for a generic FHS Linux,
            # so their binaries ask for /lib64/ld-linux-x86-64.so.2 — on NixOS
            # that's a stub that only prints an error, not a real loader. Their
            # C++/LLVM dependencies (libc++, libLLVM, libgcc_s, ...) all ship
            # inside the toolchain's own lib/ via an $ORIGIN rpath already; only
            # glibc itself (libc, libm, libpthread, libdl, librt + the loader)
            # is missing, so repoint the interpreter and add glibc to the
            # search path instead of pulling in nix-ld system-wide. Re-enter
            # this shell after `elan` installs a new toolchain version to patch it.
            dynamic_linker="$(cat ${pkgs.stdenv.cc}/nix-support/dynamic-linker)"
            export LD_LIBRARY_PATH="${pkgs.glibc}/lib''${LD_LIBRARY_PATH:+:}$LD_LIBRARY_PATH"
            for toolchain_bin in "$HOME"/.elan/toolchains/*/bin/*; do
              [ -f "$toolchain_bin" ] && [ ! -L "$toolchain_bin" ] || continue
              current=$(patchelf --print-interpreter "$toolchain_bin" 2>/dev/null) || continue
              [ "$current" = "$dynamic_linker" ] || patchelf --set-interpreter "$dynamic_linker" "$toolchain_bin"
            done

            elan --version
          '';
        };

      }
    );

}
