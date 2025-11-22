# This Flake is based on information and examples from [1].
# NOTE/TODO/WARNING: This flake needs binary caching for the CUDA packages to be usable in practice.
# Building these packages is an EXTREMELY slow process on consumer hardware. Binary cachine set-up
# instructions can be found here: [2].
# [1]: https://wiki.nixos.org/wiki/CUDA
# [2]: https://wiki.nixos.org/wiki/CUDA#Setting_up_CUDA_Binary_Cache

{
  description = "CUDA Machine Learning development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        config.cudaSupport = true;
        config.cudaVersion = "12";
      };
      # TODO: Change according to the driver used: stable, beta
      nvidiaPackage = pkgs.linuxPackages.nvidiaPackages.stable;
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        # The buildInputs packages are part of the baseline provided by [1].
        buildInputs = with pkgs; [
          ffmpeg
          fmt.dev
          cudaPackages.cuda_cudart
          cudatoolkit
          nvidiaPackage
          cudaPackages.cudnn
          libGLU
          libGL
          xorg.libXi
          xorg.libXmu
          freeglut
          xorg.libXext
          xorg.libX11
          xorg.libXv
          xorg.libXrandr
          zlib
          ncurses
          stdenv.cc
          binutils
          uv
        ];

        # These packages are optional. Here, they are also useful for testing the flake. Remove them if you do not need them.
        packages = with pkgs; [
          (python312.withPackages (
            ps: with ps; [
              # Libraries
              torch
              torchvision
              opencv
              albumentations
              albucore
              numpy
              polars
              matplotlib

              # # Tooling
              python-lsp-server
              jupyter
              ipykernel
              ipython
            ]
          ))
        ];

        shellHook = ''
          export LD_LIBRARY_PATH="${nvidiaPackage}/lib:$LD_LIBRARY_PATH"
          export CUDA_PATH=${pkgs.cudatoolkit}
          export EXTRA_LDFLAGS="-L/lib -L${nvidiaPackage}/lib"
          export EXTRA_CCFLAGS="-I/usr/include"
          export CMAKE_PREFIX_PATH="${pkgs.fmt.dev}:$CMAKE_PREFIX_PATH"
          export PKG_CONFIG_PATH="${pkgs.fmt.dev}/lib/pkgconfig:$PKG_CONFIG_PATH"
        '';
      };
    };
}
