{
  lib,
  stdenv,
  mkShell,
  boogie,
  cvc5,
}:
mkShell {
  packages = [
    boogie
    cvc5
  ];
}
