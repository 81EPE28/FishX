# FishX

Decoupled, minimal NixOS fork (`x86_64-linux` first) separating init, shell, and coreutils from system configuration. Fork of [finix](https://github.com/finix-community/finix); mirrored on Tangled and IPFS.

## Non-Negotiable Rules

- **Static linking & small libc**: Build static binaries (`-static`) against `musl` (`bootMusl`). Reject `glibc` NSS, locale, and dynamic-linker bloat.
- **Minimal C99/POSIX toolchains**: Build standalone C packages in `F-pkgs` via `mkTccPkg` (`tinycc-musl` + `bootMusl`). Reject `gcc`, `clang`, `llvm`, `rust`, `python3`, `perl`, `bison`, `cmake`, `meson`, and `autotools`.
- **Opt-in only**: Pull nothing by default. Drop default `docs/`, `fonts/`, and NixOS compatibility assumptions unless explicitly requested. Evaluate zero modules by default in `modules/default.nix`.
- **Polyrepo boundaries**: Keep standalone packages and minimal shell/build helpers in `F-pkgs`; keep `FishX` focused on system modules, activation, and init decoupling. Pin inputs via URLs; never hardcode paths, shells, or toolchains.

## Execution Roadmap

- [x] Port `F-pkgs/pkgs/mk-tcc-pkg.nix` and `F-pkgs` recipes from `stdenvNoCC` / `pkgs.fetch*` to `builtins.derivation`, `builtins.fetchurl`, and `builtins.fetchGit`.
- [x] Strip non-POSIX `sleep 0.1` and `X-mount.mkdir` from `modules/finit / sinit/mount.nix`, remove non-POSIX shell checks from `modules/boot/default.nix` and `modules/finit / sinit/switch-to-configuration.sh`, and drop `stdenvNoCC`/`pkgsMusl`/`oksh` from `pkgs/minimal-bootstrap.nix` and `shell.nix`.
- [x] Set `modules/default.nix` to evaluate zero modules by default and clean `glibc`/`info`/`policycoreutils` coupling (`4b6f28d`, `3f9199b`, `modules/environment/default.nix`, `modules/finit / sinit/tmpfiles.nix`).
- [ ] Commit and push `F-bootstrap/default.nix`, switch `F-pkgs` from `nixPkgs.minimal-bootstrap` to `F-bootstrap` direct `./src` evaluation, and build/verify static `sbase`, `ubase`, `qbe`, `cproc`, `samurai`, and `sdhcp`.
- [ ] Migrate pinning from `lon.nix` / `lon.lock` to Nixtamal (`manifest.kdl` + `nix/tamal/` with `fetch-time=eval` and `sha256` on `archive`/`git` inputs) across `F-bootstrap`, `F-pkgs`, and `FishX`.
- [ ] Replace remaining `bash` (`pkgs.runtimeShell`), `coreutils`, and `gnumake` coupling in `FishX` with `dash`, `sbase`, `ubase`, and `samurai` from `F-pkgs`.
- [ ] Decouple `sources.nixpkgs` and NixOS module bloat (the Original Sin) and wire `finit / sinit`, `sinit`, `sdhcp`, `smdev`, `nldev`, and `mrsh`.
- [ ] Expand to `aarch64-linux`, RISC-V, mobile, routers, and non-Turing-complete configuration exploration.

## References & Lineage

- **Inspiration & lists**: [oasis](https://github.com/oasislinux/oasis), [suckless rocks/sucks](https://suckless.org/rocks/), [cat-v harmful software](https://harmful.cat-v.org/)
- **Foundations**: [Coupling](https://en.wikipedia.org/wiki/Coupling_(computer_programming)), [Cohesion](https://en.wikipedia.org/wiki/Cohesion_(computer_science)), [KISS](https://en.wikipedia.org/wiki/KISS_principle), [Unix philosophy](https://en.wikipedia.org/wiki/Unix_philosophy), [Dependent type](https://en.wikipedia.org/wiki/Dependent_type), [Region-based memory management](https://en.wikipedia.org/wiki/Region-based_memory_management), *The Unix Programming Environment* (Kernighan & Pike), *Types and Programming Languages* (Pierce)
- **Ecosystem**: [sigil](https://git.sr.ht/~ehmry/sigil) (in honor of ehmry), [microvm.nix](https://github.com/microvm-nix/microvm.nix), [micro-finix](https://github.com/TinHead/micro-finix), [sixos](https://codeberg.org/amjoseph/sixos/commits/branch/master), [solnix](https://codeberg.org/solnix), [nixbsd](https://github.com/nix-community/nixbsd), [slam](https://worker.informatics.coop/slam/)
