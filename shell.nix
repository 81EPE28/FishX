{
  pkgs ? null,
  fPkgs ? null,
  system ? "x86_64-linux",
  builderBin ? null,
}:
let
  sources = import ./lon.nix;
  resolvedFPkgs =
    if fPkgs != null then
      fPkgs
    else
      import sources.f_pkgs { inherit pkgs system; };
  shBin =
    if builderBin != null then
      builderBin
    else
      if resolvedFPkgs ? mrsh && resolvedFPkgs.mrsh != null then "${resolvedFPkgs.mrsh}/bin/mrsh" else "${resolvedFPkgs.sbase}/bin/sh";
in
builtins.derivation {
  name = "finix-shell";
  inherit system;
  builder = shBin;
  args = [
    "-c"
    "mkdir -p \"$out\""
  ];
}
