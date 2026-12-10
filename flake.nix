{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    crane = {
      url = "github:ipetkov/crane";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      crane,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        craneLib = crane.mkLib pkgs;

        runtimeDeps = (
          with pkgs;
          [
            pkg-config
            libxkbcommon
            alsa-lib
            udev
            # wayland
            # vulkan-loader
            stdenv.cc.libc
            z3
          ]
          # ++ (with xorg; [
          #   libXcursor
          #   libXrandr
          #   libXi
          #   libX11
          # ])
        );
      in
      {
        devShells.default = craneLib.devShell {
          # LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath runtimeDeps}";
          LIBCLANG_PATH = "${pkgs.libclang.lib}/lib";

          packages =
            with pkgs;
            [
              swi-prolog
              (pkgs.callPackage ./prolog-fmt.nix { })
              rustfmt
              rust-analyzer
              rustPackages.clippy
              rustup
            ]
            ++ runtimeDeps;
        };
      }
    );
}
