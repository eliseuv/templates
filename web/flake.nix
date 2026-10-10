{
  description = "Web development environment (Node.js/npm)";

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

            # Runtime & package manager (npm is bundled with nodejs)
            nodejs

            # Language & LSP
            typescript
            typescript-language-server

            # Formatting
            prettier

          ];

          shellHook = ''
            node --version
            npm --version
          '';
        };

      }
    );

}
