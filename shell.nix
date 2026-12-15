{
  pkgs ? null,
  fPkgs ? null,
  system ? "x86_64-linux",
  builderBin ? null,
  mkdirBin ? null,
  extraPath ? "",
}:
let
  sources = import ./nix/tamal { inherit system; };
  resolvedFPkgs =
    if fPkgs != null then
      fPkgs
    else
      import sources.f_pkgs (if pkgs != null then { inherit pkgs system; } else { inherit system; });
  fallbackPkgs =
    if (builderBin == null || mkdirBin == null) && pkgs == null then
      import sources.nixpkgs { inherit system; }
    else
      pkgs;
  shBin =
    if builderBin != null then
      builderBin
    else if fallbackPkgs != null && fallbackPkgs ? dash && fallbackPkgs.dash != null then
      "${fallbackPkgs.dash}/bin/dash"
    else
      "/bin/sh";
  resolvedMkdir =
    if mkdirBin != null then
      mkdirBin
    else if resolvedFPkgs ? sbase && resolvedFPkgs.sbase != null then
      "${resolvedFPkgs.sbase}/bin/mkdir"
    else if fallbackPkgs != null && fallbackPkgs ? coreutils && fallbackPkgs.coreutils != null then
      "${fallbackPkgs.coreutils}/bin/mkdir"
    else
      "mkdir";
  mkCmd = "\"${resolvedMkdir}\" -p \"$out\"";
  drvPath =
    builtins.concatStringsSep ":" (
      builtins.filter (p: p != "") [
        extraPath
        (if resolvedFPkgs ? sbase && resolvedFPkgs.sbase != null then "${resolvedFPkgs.sbase}/bin" else "")
      ]
    );
in
builtins.derivation ({
  name = "finix-shell";
  inherit system;
  builder = shBin;
  args = [
    "-c"
    mkCmd
  ];
} // (if drvPath != "" then { PATH = drvPath; } else {}))
