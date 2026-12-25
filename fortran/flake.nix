{
  description = "Fortran development environment";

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
            gfortran

            # LSP
            fortls

            # Formatter
            fprettify

            # Debug
            gdb

            # Project
            gnumake
            fortran-fpm

            # Libraries
            # blas
            # lapack

          ];

          shellHook = ''
            gfortran --version | head -n 1
          '';
        };

      }
    );

}
