{
  description = "C++ development environment";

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

            # Compiler
            gcc

            # LSP, formatter & linter
            clang-tools

            # Debug
            gdb
            valgrind

            # Lint
            cppcheck

            # Project
            cmake
            ninja
            gnumake
            pkg-config
            bear

            # Libraries
            # eigen

          ];

          # Needed for runtime linking if shared libraries are used above
          # LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [ ];

          shellHook = ''
            g++ --version | head -n 1
          '';
        };

      }
    );

}
