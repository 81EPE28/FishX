{
  pkgs ? null,
  fPkgs ? null,
  system ? "x86_64-linux",
  builderBin ? null,
}:
let
  sources = import ../lon.nix;
  resolvedFPkgs =
    if fPkgs != null then
      fPkgs
    else
      import sources.f_pkgs { inherit pkgs system; };
  tinyccCompiler = resolvedFPkgs.tccCompiler;
  tinyccLibs = resolvedFPkgs.tccLibs;
  bootMusl = resolvedFPkgs.bootMusl;
  mkdirBin = "${resolvedFPkgs.sbase}/bin";
  shBin =
    if builderBin != null then
      builderBin
    else
      if resolvedFPkgs ? mrsh && resolvedFPkgs.mrsh != null then "${resolvedFPkgs.mrsh}/bin/mrsh" else "${resolvedFPkgs.sbase}/bin/sh";
  probeSrc = builtins.toFile "probe.c" ''
    #include <unistd.h>
    int main(void) {
      return write(1, "ok\n", 3) < 0 ? 1 : 0;
    }
  '';
  mkProbe = name: outPath:
    builtins.derivation {
      inherit name system;
      builder = shBin;
      args = [
        "-c"
        ''
          set -e
          export PATH="${mkdirBin}:$PATH"
          mkdir -p "$out/bin"
          "${tinyccCompiler}/bin/tcc" -static -B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "${probeSrc}" -o "${outPath}"
        ''
      ];
    };
in
{
  inherit tinyccCompiler tinyccLibs bootMusl;
  dash = resolvedFPkgs.mrsh;
  staticProbe = mkProbe "finix-minimal-probe" "$out/bin/probe";
  muslTccProbe = mkProbe "finix-musl-tcc-probe" "$out/bin/probe";
  minimalShell = import ../shell.nix {
    inherit pkgs system;
    fPkgs = resolvedFPkgs;
    builderBin = shBin;
  };
}
