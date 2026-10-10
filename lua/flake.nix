{
  description = "Lua development environment";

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

            # Interpreter & package manager
            lua5_4
            lua54Packages.luarocks

            # LSP
            lua-language-server

          ];

          shellHook = ''
            lua -v
          '';
        };

      }
    );

}
