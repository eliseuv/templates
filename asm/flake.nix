{
  description = "x86_64 assembly (NASM) development environment";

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

            # Assembler
            nasm

            # LSP
            asm-lsp

            # Linker & object tools (ld, objdump, readelf, ...)
            binutils

            # Debugger
            gdb

            # Project
            gnumake

          ];

          shellHook = ''
            nasm --version
          '';
        };

      }
    );

}
