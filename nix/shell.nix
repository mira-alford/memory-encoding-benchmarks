{
  lib,
  stdenv,
  mkShell,
  boogie,
  cvc5,
  pkgsCross,

  # pac-nix packages:
  ddisasm,
  gtirb-semantics,
  gtirb-pprinter,
  basil,
  asli,
  bincaml,
}:
mkShell {
  packages = [
    boogie
    cvc5

    pkgsCross.aarch64-multiplatform.pkgsBuildHost.gcc
    pkgsCross.aarch64-multiplatform.pkgsBuildHost.clang
    pkgsCross.aarch64-multiplatform.pkgsBuildHost.llvmPackages.clang
    pkgsCross.aarch64-multiplatform-musl.pkgsBuildHost.gcc
    pkgsCross.aarch64-multiplatform-musl.pkgsBuildHost.clang
    pkgsCross.aarch64-multiplatform-musl.pkgsBuildHost.llvmPackages.clang

    ddisasm
    gtirb-semantics
    gtirb-pprinter
    basil
    asli
    bincaml
  ];
}
