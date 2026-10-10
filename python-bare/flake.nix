{
  description = "Minimal Python development environment";

  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      flake-utils,
      nixpkgs,
      ...
    }@inputs:

    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [

            python3
            python3Packages.pip
            python3Packages.virtualenv

            # Tools
            ruff
            basedpyright

          ];
        };

      }
    );

}
