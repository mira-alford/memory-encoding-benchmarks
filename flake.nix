{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    pac-nix.url = "github:katrinafyi/pac-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      pac-nix,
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
          pac-nix,
          ...
        }:
        {
          devShells = {
            default = ./nix/shell.nix;
          };
        };
    };
}
