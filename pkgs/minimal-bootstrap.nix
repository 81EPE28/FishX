{
  pkgs ? null,
  fPkgs ? null,
  system ? "x86_64-linux",
  builderBin ? null,
  mkdirBin ? null,
  extraPath ? "",
}:
let
  sources = import ../nix/tamal { inherit system; };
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
  tinyccCompiler = resolvedFPkgs.tccCompiler;
  tinyccLibs = resolvedFPkgs.tccLibs;
  bootMusl = resolvedFPkgs.bootMusl;
  resolvedMkdirBin =
    if mkdirBin != null then
      mkdirBin
    else if resolvedFPkgs ? sbase && resolvedFPkgs.sbase != null then
      "${resolvedFPkgs.sbase}/bin"
    else if fallbackPkgs != null && fallbackPkgs ? coreutils && fallbackPkgs.coreutils != null then
      "${fallbackPkgs.coreutils}/bin"
    else
      "";
  shBin =
    if builderBin != null then
      builderBin
    else if fallbackPkgs != null && fallbackPkgs ? dash && fallbackPkgs.dash != null then
      "${fallbackPkgs.dash}/bin/dash"
    else
      "/bin/sh";
  drvPath =
    builtins.concatStringsSep ":" (
      builtins.filter (p: p != "") [
        extraPath
        resolvedMkdirBin
        (if resolvedFPkgs ? sbase && resolvedFPkgs.sbase != null then "${resolvedFPkgs.sbase}/bin" else "")
      ]
    );
  probeSrc = builtins.toFile "probe.c" (
    "#include <unistd.h>\n"
    + "int main(void) {\n"
    + "  return write(1, \"ok\\n\", 3) < 0 ? 1 : 0;\n"
    + "}\n"
  );
  mkProbe = name: outPath:
    let
      probeCmd =
        "set -e\n"
        + "mkdir -p \"$out/bin\"\n"
        + "\"${tinyccCompiler}/bin/tcc\" -static -B\"${tinyccLibs}/lib\" -I\"${bootMusl}/include\" -L\"${bootMusl}/lib\" \"${probeSrc}\" -o \"${outPath}\"\n";
    in
    builtins.derivation ({
      inherit name system;
      builder = shBin;
      args = [
        "-c"
        probeCmd
      ];
    } // (if drvPath != "" then { PATH = drvPath; } else {}));
in
{
  inherit tinyccCompiler tinyccLibs bootMusl;
  dash = if fallbackPkgs != null && fallbackPkgs ? dash then fallbackPkgs.dash else null;
  staticProbe = mkProbe "finix-minimal-probe" "$out/bin/probe";
  muslTccProbe = mkProbe "finix-musl-tcc-probe" "$out/bin/probe";
  minimalShell = import ../shell.nix {
    inherit pkgs system builderBin mkdirBin extraPath;
    fPkgs = resolvedFPkgs;
  };
}
