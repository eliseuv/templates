{
  description = "Python development environment for numerical computing";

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

            (python3.withPackages (
              pypkgs: with pypkgs; [
                numpy
                scipy
                pandas
                matplotlib
              ]
            ))

            # Tools
            ruff
            basedpyright

          ];
        };

      }
    );

}
