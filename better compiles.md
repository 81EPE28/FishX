# Better Compilers: Avoiding GCC & LLVM

## Why Reject GCC & LLVM

- **Closure & Bootstrap Bloat**: Pulling `gcc` or `llvm`/`clang` drags multi-gigabyte C++ codebases, recursive bootstrap stages, `glibc` assumptions, Python/Perl build scripts, and hundreds of extra derivations into the dependency graph. In `F-bootstrap`, a static `musl` + `tinycc` closure builds `dash` in **286** derivations (`tcc-musl-leaf-probe` at **284**) with `gcc-16.2.0=0` and `glibc-2.44=0`.
- **C++ Self-Hosting Trap**: Both GCC (since 4.8) and LLVM are implemented in C++, requiring an existing C++ toolchain to build from source and breaking clean `stage0-posix` -> `mes` -> `tcc` -> `musl` source-to-binary auditability.
- **Unnecessary Optimization Complexity**: Modern GNU/LLVM pipelines spend enormous compile time and complexity chasing marginal codegen gains while introducing undefined-behavior miscompilations, opaque IR layers, and massive attack surfaces. Small, single-pass or SSA-minimal C compilers emit predictable machine code in a fraction of the time.
- **Vendor & Dialect Lock-In**: Relying on GCC/Clang extensions (`__attribute__` sprawl, GNU C dialect quirks, linker/assembler coupling) prevents software from compiling cleanly with standard C99/C11 compilers.

## Better Compilers to Use Instead

- **`tinycc` (`tcc`)** — https://repo.or.cz/tinycc.git (mirror: https://github.com/mirror/tinycc)
  - Single-pass C99/C11 compiler with built-in assembler and linker (`tcc -ar`), ideal for `mkTccPkg` static `musl` builds and fast bootstrap leaf closures.
- **`qbe`** — https://c9x.me/compile/ (mirror: https://github.com/ibara/qbe)
  - Lightweight SSA compiler backend (~10% the complexity of LLVM) targeting `x86_64`, `aarch64`, and `riscv64` with ~70% of GCC's codegen speed at a fraction of the code size.
- **`cproc`** — https://github.com/michaelforney/cproc
  - Clean C11 frontend targeting `qbe`, used in `oasis` for portable, auditable static builds without GNU extensions.
- **`lacc`** — https://github.com/larmel/lacc
  - Simple, self-hosting C89/C99 compiler with clean internals and zero external dependencies.
- **`scc`** — https://www.simple-cc.org/
  - Suckless Simple C Compiler designed for portability, small binaries, and straightforward architecture.
- **`8c` / Plan 9 C compilers** — https://github.com/9fans/plan9port
  - Ken Thompson's fast, non-GNU C toolchain model emphasizing clean extensions and instant compilation.

## A Short History of Fabrice Bellard & TinyCC

- **2001 — Obfuscated Tiny C Compiler (`otcc`)**: French programmer Fabrice Bellard (creator of FFmpeg, QEMU, QuickJS, and TinyGL) wrote `otcc` to win the 2001 International Obfuscated C Code Contest (IOCCC)—a self-compiling subset of C fitting in ~2 KB of source code that emitted i386 machine code directly into memory and executed it on the fly.
- **2002–2004 — Expansion into `TinyCC` (`tcc`) & `TCCBOOT`**: Bellard expanded `otcc` into a full ISO C99 compiler (`tcc`) complete with its own integrated assembler and ELF linker, compiling C code roughly 9x faster than GCC at the time. In 2004, he demonstrated `TCCBOOT`, booting a Linux kernel directly from uncompiled C source code in ~10–15 seconds.
- **Bootstrap & Supply-Chain Legacy**: Because `tcc` is small, written in plain C, and free of C++ self-hosting dependencies, it became the critical bridge in reproducible source-bootstrapping chains (`stage0-posix` -> `mes` -> `tcc` -> `musl`), enabling auditable builds and defenses against Thompson-style "Trusting Trust" compiler backdoors.

## Propaganda & References

- **cat-v Harmful Software (GCC)**: https://harmful.cat-v.org/software/GCC
- **cat-v Harmful Software Index**: https://harmful.cat-v.org/software/
- **suckless.org — Software That Rocks (Compilers)**: https://suckless.org/rocks/
- **suckless.org — Software That Sucks**: https://suckless.org/sucks/
- **Fabrice Bellard's `otcc` Page**: https://bellard.org/otcc/
- **TinyCC Official Project Page**: https://bellard.org/tcc/
- **QBE Compiler Backend**: https://c9x.me/compile/
- **Oasis Linux (Static `cproc`/`qbe` + `musl` Distro)**: https://github.com/oasislinux/oasis
- **Bootstrappable Builds Project**: https://bootstrappable.org/
