{
  description = "FPGA flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = [
            pkgs.gnumake
            pkgs.pkg-config
            pkgs.iverilog
            pkgs.gtkwave
            pkgs.yosys
            pkgs.graphviz
            
            pkgs.python313Packages.matplotlib
            pkgs.python313Packages.numpy
          ];

          buildInputs = [
            pkgs.git
            pkgs.coreutils
            
          ];
        };
      });
}