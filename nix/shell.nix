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

  # rust dev
  rustPlatform,
  cargo,
  rustc,
  rust-analyzer,
  rustfmt,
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

    cargo
    rustc
    rust-analyzer
    rustfmt
  ];

  RUST_SRC_PATH = "${rustPlatform.rustLibSrc}";
}
