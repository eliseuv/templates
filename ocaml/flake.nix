{
  description = "OCaml development environment";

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

            # Compiler & build
            ocaml
            dune_3
            opam

            # REPL
            ocamlPackages.utop

            # LSP & formatting
            ocamlPackages.ocaml-lsp
            ocamlformat

          ];

          shellHook = ''
            ocaml -version
          '';
        };

      }
    );

}
