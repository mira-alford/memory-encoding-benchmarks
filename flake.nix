{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    pac-nix.url = "github:katrinafyi/pac-nix";
    # bincaml.url = "github:agle/bincaml?ref=memory-encoding";
    bincaml.url = "path:/home/mcarthur/development/PAC/bincaml/";
  };

  outputs =
    {
      self,
      nixpkgs,
      pac-nix,
      bincaml,
    }@args:
    let
      inherit (nixpkgs) lib;
      inherit (import ./nix/flake-for-all-systems.nix { lib = lib; })
        flake-for-all-systems
        ;
    in
    flake-for-all-systems args {
      overlays = { };
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"

      ];
      perSystem =
        {
          self,
          system,
          nixpkgs,
          ...
        }:
        let
          overlay = final: prev: {
            ddisasm = pac-nix.packages.${system}.ddisasm;
            gtirb-semantics = pac-nix.packages.${system}.gtirb-semantics;
            gtirb-pprinter = pac-nix.packages.${system}.gtirb-pprinter;
            basil = pac-nix.packages.${system}.basil;
            asli = pac-nix.packages.${system}.asli;
            bincaml = bincaml.outputs.defaultPackage.${system};
          };
          pkgs = import pac-nix.inputs.nixpkgs {
            inherit system;
            overlays = [ overlay ];
          };
        in
        {
          devShells = {
            default = pkgs.callPackage ./nix/shell.nix { };
          };
        };
    };
}
