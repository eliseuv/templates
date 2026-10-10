{
  description = "Rocq (formerly Coq) development environment";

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

            # Prover
            rocqPackages.rocq-core

            # LSP (still published under the pre-rename coqPackages set)
            coqPackages.coq-lsp

          ];

          shellHook = ''
            rocq --version
          '';
        };

      }
    );

}
