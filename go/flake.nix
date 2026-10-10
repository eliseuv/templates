{
  description = "Go development environment";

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

            # Compiler & tools
            go
            gotools

            # LSP
            gopls

            # Debug
            delve

            # Lint
            golangci-lint

          ];

          shellHook = ''
            go version
          '';
        };

      }
    );

}
