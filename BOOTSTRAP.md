# Bootstrap State, Metrics & Operations

## Active First Sin

`F-pkgs` still draws `buildTools` (`coreutils-musl`, `gnumake-musl`, `gnutar-musl`, `gnused`, `gawk`, `findutils`, `gnugrep`, `gzip`, `bzip2`, `xz`) from `nixPkgs.minimal-bootstrap` instead of `F-bootstrap`'s direct `./src` evaluation. `F-bootstrap/default.nix` already instantiates `./src` directly (`/nix/store/sr6ppn037n8iqldpl9l2yws0nw96m5qr-musl-1.2.6.drv` and `/nix/store/4181fqn0k0mvnsa3ji9xp0wb392xjq7x-tinycc-musl-unstable-2025-12-03-compiler.drv`), and `/nix/store/3d53fafx57x7gmci9ihig321z00q6akv-finix-shell.drv` evaluates to **288** derivations (`dash-0.5.13.5.drv` present; `gcc-16.2.0=0`, `glibc-2.44=0`, `coreutils-static-9.11=0`, `python3=0`, `perl-5=0`, `bison-3=0`).

## Verified Closure Metrics

| Target / Artifact | Closure (`.drv`) | Status |
| :--- | :--- | :--- |
| `.#devShells.x86_64-linux.default` (`nixfmt` + `statix`) | 1,689 | Baseline |
| `.#devShells.x86_64-linux.minimal` | 1,399 | Verified |
| `.#devShells.x86_64-linux.default` (`fPkgs.mrsh` + `fPkgs.sbase`) | 1,286 | Superseded by `builtins.derivation` cutover |
| `F-pkgs` static ELF builds (`samurai`, `cproc`, `qbe`, `ubase`, `sbase`) | 1,283 | Verified (0 dynamic sections) |
| `.#packages.x86_64-linux.musl-tcc-probe` | 726 | Verified (`finix-musl-tcc-ok`) |
| `dash-0.5.13.5-builtins-fetch` (`builtins.derivation` + `builtins.fetchurl` + `tinycc-musl` + `bootMusl`) | 286 | Verified (`gcc-16.2.0`: 0, `glibc-2.44`: 0, `coreutils-static`: 0) |
| `tcc-musl-leaf-probe` | 284 | Verified leaf floor |
| `pkgs.minimal-bootstrap.musl` / `musl-tcc` / `tinycc-bootstrappable.compiler` | 283 / 244 / 153 | Verified |

## Verified Artifacts & Engineering Rules

- **Bootstrap & Static `dash`**:
  - `https://github.com/81EPE28/F-bootstrap` (`main`) holds vendored `src/`, `nix/tamal/`, `default.nix`, and `flake.nix`.
  - `F-bootstrap/default.nix` evaluates `./src` directly using `lib`, `config = { contentAddressedByDefault = false; }`, `buildPlatform`, `hostPlatform`, `checkMeta` (`assertValidity` + `commonMeta`), and `mkFetchurl` (`resolveMirror`).
  - `/nix/store/lwd6r37cp1f037rx9n38jvszqx0cx4wj-dash-0.5.13.5` is built statically via `mkTccPkg` (`tinycc-musl` + `bootMusl`); `readelf -d` confirms no dynamic section.
- **`mkTccPkg` (`F-pkgs/pkgs/mk-tcc-pkg.nix`)**:
  - Accepts `{ stdenvNoCC, gnumake, tinyccCompiler, tinyccLibs, bootMusl }` and returns `{ pname, version, src, extraMakeFlags ? [ ] } -> derivation`.
  - Wraps `tcc` in `$TMPDIR/bin/tcc-static` (`exec "${tinyccCompiler}/bin/tcc" -static -B"${tinyccLibs}/lib" -I"${bootMusl}/include" -L"${bootMusl}/lib" "$@"`) and sets `CC`, `LD`, `AR="${tinyccCompiler}/bin/tcc -ar"`, `RANLIB=true`, and `LDFLAGS="-static ..."`.
- **Mandatory Rules**:
  - Use `mkTccPkg` in `F-pkgs/pkgs/` for standalone C/Makefile tools; use `pkgs.pkgsStatic.<pkg>` only when upstream recipes avoid heavy closures.
  - Never compile `F-pkgs` packages with `pkgs.pkgsMusl` (it pulls a 242-`.drv` cross-build of `python3`/`tzdata`/`tcl`).
  - Pass only the exact `buildTools` each package needs rather than all 10 unconditionally, and drop unused `nixPkgs` evaluation in `F-pkgs/default.nix`.
  - Keep `F-nix` free of hardcoded package/toolchain shell wrappers; run `git add` on new `.nix` files before `nix build`; use URLs everywhere rather than local paths.
  - Reuse existing modules instead of rewriting them: `modules/programs/{sdhcp,sh,openresolv}/default.nix`, `modules/finit/{default,initrd,mount,tty,tmpfiles}.nix`, `modules/finit/switch-to-configuration.sh`, `overlays/decoupling-init.nix`, and `pkgs/finix-setup/{default.nix,finix-setup.c}`.

## Toolchain Reality Check

- **Seed-to-`musl` (`stage0-posix` -> `mes` -> `tinycc` -> `musl`)**: Delivers small, static C99/POSIX binaries (`dash`, `sdhcp`, `sbase`, `ubase`, `samurai`, `qbe`, `cproc`) with minimal closures. `tcc` lacks several GCC extensions, heavy C11/C++ features, and complex autoconf/libtool setups—use explicit `ar`/`ranlib`/`cc` shims or switch to `cproc` + `qbe` where required.
- **`oasis` (`oasislinux/oasis`)**: Provides a clean static Linux userland and KISS model with conventional toolchains rather than a `stage0`/`mes` seed chain; keep the `F-bootstrap` + `F-pkgs` + `F-nix` split intact.
- **`stagex` (`stagex/stagex`)**: Covers full-source multi-runtime bootstrapping (`go`, `rust`, `python`, `c`) at the cost of large graphs and build times; keep heavy runtimes out of core `F-nix` shells and system activation.

## Immediate Actions

1. Commit and push `F-bootstrap/default.nix`, route `F-pkgs` directly to `F-bootstrap` instead of `nixPkgs.minimal-bootstrap`, prune unneeded `glibc`/`python`/`gcc-latest` branches, and build/verify `sbase`, `ubase`, `qbe`, `cproc`, `samurai`, and `sdhcp` via `mkTccPkg`.
2. Replace hardcoded `/bin/sh` and `SHELL=/bin/sh` assumptions in `mk-tcc-pkg.nix` with `F-pkgs`'s static `dash` and `sbase` tools where appropriate.
3. Pin inputs via Nixtamal (`manifest.kdl` + generated `nix/tamal/` using `fetch-time=eval` and `sha256` on `archive`/`git` inputs) across `F-bootstrap`, `F-pkgs`, and `FishX`.
4. Replace remaining `bash`, `coreutils`, and `gnumake` coupling in `F-nix` with `dash`, `sbase`, `ubase`, and `samurai`, verify `nix-store -qR` closures, and attack the Original Sin (`sources.nixpkgs` and NixOS module graph).
