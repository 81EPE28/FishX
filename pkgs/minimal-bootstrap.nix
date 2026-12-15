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
  defaultTcc = /. + "/nix/store/55gf9wr64zc3891fc1p5wrx6ay1clsll-tinycc-musl-unstable-2025-12-03-compiler";
  defaultMusl = /. + "/nix/store/jzhbfvdalclia97i0d9sdlxj1y3jn20j-musl-1.2.6";
  defaultTccLib = /. + "/nix/store/zk4iblyjasc10b5z93ppf3b0wxp7cin0-tcc-lib";
  defaultMkdirBin = "${/. + "/nix/store/i1gy8r1bfg3z777vihxg6pfdgi272mx1-pkg"}/bin";
  tinyccCompiler =
    if resolvedFPkgs ? tccCompiler && resolvedFPkgs.tccCompiler != null then
      resolvedFPkgs.tccCompiler
    else
      defaultTcc;
  tinyccLibs =
    if resolvedFPkgs ? tccLibs && resolvedFPkgs.tccLibs != null then
      resolvedFPkgs.tccLibs
    else
      defaultTccLib;
  bootMusl =
    if resolvedFPkgs ? bootMusl && resolvedFPkgs.bootMusl != null then
      resolvedFPkgs.bootMusl
    else
      defaultMusl;
  resolvedMkdirBin =
    if mkdirBin != null then
      mkdirBin
    else if resolvedFPkgs ? sbase && resolvedFPkgs.sbase != null then
      "${resolvedFPkgs.sbase}/bin"
    else if fallbackPkgs != null && fallbackPkgs ? coreutils && fallbackPkgs.coreutils != null then
      "${fallbackPkgs.coreutils}/bin"
    else
      defaultMkdirBin;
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
        + "\"${tinyccCompiler}/bin/tcc\" -static -B\"${tinyccLibs}\" -I\"${bootMusl}/include\" -L\"${tinyccLibs}\" -L\"${bootMusl}/lib\" \"${probeSrc}\" -o \"${outPath}\"\n";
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
