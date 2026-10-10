{
  description = "Python machine learning development environment (TensorFlow)";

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
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
      in
      {

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [

            # TensorFlow's dependencies do not support nixpkgs' default python3 (3.14) yet
            (python313.withPackages (
              pypkgs: with pypkgs; [
                numpy
                scipy
                scikit-learn
                tensorflow
              ]
            ))

            # Tools
            ruff
            basedpyright

          ];

          # CUDA
          # cudatoolkit
          # cudaPackages.cudnn

          # shellHook = ''
          #   export CUDA_PATH=${pkgs.cudatoolkit}
          #   export LD_LIBRARY_PATH=${pkgs.linuxPackages.nvidia_x11}/lib:${pkgs.ncurses5}/lib
          #   export EXTRA_LDFLAGS="-L/lib -L${pkgs.linuxPackages.nvidia_x11}/lib"
          #   export EXTRA_CCFLAGS="-I/usr/include"
          # '';

        };

      }
    );

}
