

















# Purge vs. Replacement

## Core System, Kernel & Init

- INSTEAD OF `systemd`, `OpenRC`, `SysVinit` -> USE THIS: `finit`, `sinit`, `perp` + POSIX `rc`
- INSTEAD OF `udev`, `eudev`, `mdevd` (`skalibs`) -> USE THIS: `smdev` + `nldev`
- INSTEAD OF `agetty` (`util-linux`) -> USE THIS: `ubase` `getty`
- INSTEAD OF `grub` -> USE THIS: direct kernel boot or minimal boot
- INSTEAD OF `NetworkManager`, `systemd-networkd`, `dhcpcd`, `dhclient` -> USE THIS: `sdhcp` + `openresolv` + `ip`
- INSTEAD OF `D-Bus` / bloated notification daemons -> USE THIS: `herbe`, `sxalert`, `tiramisu`
- INSTEAD OF `ALSA` -> USE THIS: `OSS4`
- INSTEAD OF `FreeBSD`, `NetBSD`, `Solaris`, bloated Linux distros -> USE THIS: `OpenBSD`, `morpheus`, `oasis`, `sxmo`
- INSTEAD OF `PAM` -> USE THIS: `Factotum`
- INSTEAD OF `sudo`, `polkit`, `elogind` -> USE THIS: direct `crypt(3)`, `shadow`, `doas`

## Libc, Compilers, Build Systems & Libraries

- INSTEAD OF `glibc` -> USE THIS: `musl` (`bootMusl`), `uClibc`, `DietLibc`
- INSTEAD OF `GCC`, `Clang`, `LLVM`, `Rust` -> USE THIS: `8c`, `tcc` (`tinycc`), `cproc`, `lacc`, `qbe`, `scc`
- INSTEAD OF `GNU autoconf/automake`, `CMake`, `meson`, `ninja`, `imake`, `scons`, `waf`, `gnumake` -> USE THIS: `samurai`, `mk`, POSIX `make` / `bmake`
- INSTEAD OF `Glib` -> USE THIS: raw C/POSIX `libc`, `p9p` C libraries, `libmowgli`, `libulz`, BSD `queue.h`/`tree.h` macros
- INSTEAD OF `GMP` -> USE THIS: `libtommath`, `TomsFastMath`, `imath`, `libzahl`, `hebimath`
- INSTEAD OF `ncurses`, `readline`, `libedit` -> USE THIS: `netbsd-curses`, `termbox`, or minimal line editing
- INSTEAD OF `OpenSSL` -> USE THIS: `BearSSL`, `Monocypher`, `LibreSSL`
- INSTEAD OF heavy compression / `gzip` bloat -> USE THIS: `pigz`, `liblzf`, `libz`, `Lzip`, `miniz`, `xz` embedded, `zlib`
- INSTEAD OF `GLib` `pkg-config` bloat -> USE THIS: `pkgconf`, `u-config`

## Shells, Core Userland, Text & Terminals

- INSTEAD OF `GNU Coreutils`, `util-linux`, `findutils`, `diffutils`, `grep`, `sed`, `gawk` -> USE THIS: `sbase` + `ubase`, Plan 9 from User Space (`plan9port`)
- INSTEAD OF `Bash`, `tcsh`, `zsh`, `fish`, `csh` -> USE THIS: `mrsh`, `dash`, `rc`, OpenBSD `pdksh`, `oksh`, `mksh`, `yash`
- INSTEAD OF `Perl`, `Ruby` -> USE THIS: `rc`, `awk`
- INSTEAD OF `PCRE` -> USE THIS: Structural Regular Expressions or plain classic/extended regexps (`awk`, `sed`, `grep`)
- INSTEAD OF `bison` -> USE THIS: `byacc`
- INSTEAD OF `GNU info` / `Texinfo` / `man-db` / enforced HTML docs -> USE THIS: `mandoc`, man pages (`roff`, `mdoc`), and source code
- INSTEAD OF `GNU Screen` -> USE THIS: `tmux`, `abduco`, `dvtm`, `mtm`
- INSTEAD OF `Vim`, `Neovim`, `Emacs`, `nano`, `Eclipse` -> USE THIS: `vis`, `neatvi`, `nextvi`, `nvi`, `mg`, `mle`, `micro`, `sim`, traditional `vi`, `Acme`, `Sam`, `ed`, `wily`, `ired`
- INSTEAD OF complex text munging -> USE THIS: `csvquote`, `json2tsv`, `md4c`, `wak`
- INSTEAD OF `head` -> USE THIS: `sed 11q`

## Graphics, X11, Wayland & Desktop

- INSTEAD OF `Xorg` -> USE THIS: `velox` (Wayland) or minimal X11 / `plan9port`
- INSTEAD OF `GTK`, `Qt`, `VxWindows`, heavy WIMP/fixed-size X apps -> USE THIS: `Tk`, `Nuklear`, `SMGUI`, `termbox`, textual interfaces, single-window ICCCM-compliant apps
- INSTEAD OF bloated WMs / terminals / launchers / lockers -> USE THIS: `dwm`, `st`, `dmenu`, `slock`
- INSTEAD OF bloated X/session/window utilities -> USE THIS: `9menu`, `clipmenu`, `ffcast`, `grabc`, `keynav`, `sxhkd`, `wjt`, `wmutils`, `xbanish`, `xhidecursor`, `xclip`, `xdotool`, `xdo`, `xzoom`

## Formats, Protocols, Storage, VCS & Web

- INSTEAD OF `SGML`, `XML`, `YAML` -> USE THIS: `JSON`, `CSV`, `ndb(6)`, plain (UTF-8) text
- INSTEAD OF `UTF-16`, `UTF-32`, `Latin-1`, other encodings -> USE THIS: `UTF-8`
- INSTEAD OF `NFS`, `SMB`, `AFS`, `WebDAV` -> USE THIS: `9P`
- INSTEAD OF `iSCSI`, `FCoE` -> USE THIS: `AoE` (ATA over Ethernet)
- INSTEAD OF `SQL` databases -> USE THIS: `Tutorial D`, `pq`, `BigTable`, plain hierarchical filesystems
- INSTEAD OF `Subversion` (`svn`) -> USE THIS: `Git`, `Mercurial` (`hg`), `CVS`, plain tarballs; static git page generators: `stagit`, `stagit-gopher`, `stagit-gemini`
- INSTEAD OF `Apache`, `lighttpd` -> USE THIS: `quark`, `darkhttpd`, `thttpd`, `merecat`, `mini_httpd`, OpenBSD `httpd`, `nginx` — or avoid HTTP
- INSTEAD OF `Jabber` and `XMPP` -> USE THIS: `IRC` (`catgirl`, `hii`, `ii`, `irc.c`, `Irc`, `ircrc`, `irssi`, `jj`, `kirc`, `quIRC`, `sic`), `STOMP`
- INSTEAD OF `IMAP` -> USE THIS: `SMAP` (Simple Mail Access Protocol)
- INSTEAD OF `SVG` -> USE THIS: `PS` (PostScript)
- INSTEAD OF `PDF` -> USE THIS: `PS` (PostScript), `DjVu`
- INSTEAD OF `EPUB` -> USE THIS: `DjVu`; lightweight document/PDF viewers: `mupdf`, `zathura`
- INSTEAD OF `Chromium` or `Firefox` -> USE THIS: `netsurf`, `Dillo`, `Abaco`, `edbrowse`, `ELinks`, `Links`, `Lynx`, `surf`, `w3m`
- INSTEAD OF `GPL`, `LGPL`, `Apache Software License`, `MPL`, `CC` -> USE THIS: `ISC`, `MIT/X`, `BSD`, `CC0`, public domain

## Everyday CLI & Media Tools

- INSTEAD OF heavy audio players -> USE THIS: `cmus`, `moc`, `mpd`, `mpg123`, `mpg321`, `mus`, `vorbis-tools`
- INSTEAD OF heavy video/media players -> USE THIS: `ffplay`, `mplayer`, `mpv`
- INSTEAD OF heavy image viewers -> USE THIS: `feh`, `imv`, `jpg`/`gif`/`bmp`/`png` (`plan9port`), `lel`, `meh`, `page` (`plan9port`), `qiv`, `nsxiv`, `xwallpaper`, `xzgv`
- INSTEAD OF heavy IM clients -> USE THIS: `bitlbee`, `CenterIM`, `irssi-xmpp`, `mcabber`, `profanity`, `ysm`
- INSTEAD OF heavy feed readers -> USE THIS: `sfeed` / `sfeed_curses`, `newsraft`, `snownews`, `zs`
- INSTEAD OF heavy file managers -> USE THIS: `lf`, `mc`, `nnn`, `noice`, `ranger`, `rover`, `sff`, `sfm`, `dfm`
- INSTEAD OF heavy password/OTP tools -> USE THIS: `oathtool`, `pinentry-dmenu`, `pass`, `spm`, `tpm`
- INSTEAD OF bloated cron / CLI utilities -> USE THIS: `scron`, `entr`, `mrandr`, `nq`, `piscou`, `precizer`, `soap`, `pv`, `smenu`, `snore`, `yt-dlp`, `zbar`, `btpd`, `baresip`, `ccv`, `libev`, `nhkd`, `pjsip`, `raycastlib`, `sdhcp`, `small3dlib`, `stb`, `TinyGL`

## Technical Rationale

- **`rust`**: Functional languages (Haskell, OCaml, F*, ReasonML, Scala, Elm) and dependent type systems (Idris, Lean4, Coq, Isabelle) give stronger safety guarantees; C gives cleaner SIMD, tight loops, and custom data structures (arenas, regions, intrusive lists) without borrow-checker friction.
- **`oksh` / `mksh`**: Avoid legacy KornShell line-editing (`emacs.c`/`vi.c`) and `curses` hooks when interactive line editing is unneeded; use `mrsh` for pure POSIX execution.
- **`agetty` (`util-linux`)**: Replace bloated TTY/login wrappers with `ubase` `getty`.
- **`grub`**: Replace heavyweight filesystem/scripting bootloaders with direct kernel boot or minimal boot.

## No Alternative Needed

- Unicode BoM in UTF-8
- IDN
- Dynamic linking (particularly in Unix systems)
- POSIX locales
- Adobe Flash
- GNOME and KDE
- Boost
- UML
- `systemd`

## Pinning & Toolchains

- INSTEAD OF `lon`, `npins`, `tacks`, or Rust-bloated toolchains -> USE THIS: `nixtamal` (OCaml—memory-safe without Rust borrow-checker or toolchain bloat)

## Pinning & Toolchains

- INSTEAD OF `lon`, `npins`, `tacks`, or Rust-bloated toolchains -> USE THIS: `nixtamal` (OCaml—memory-safe without Rust borrow-checker or toolchain bloat)

# some sources / propaganda
https://harmful.cat-v.org/software/
https://suckless.org/sucks/
https://suckless.org/rocks/
