{
  description = "A collection of overlays, modules, libs, and templates for working with finix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/a349d4b3ce421fa2a68b233bf13609665ebf0884";
    f-bootstrap = {
      url = "git+file:///home/omen/Documents/Fshix/F-bootstrap?ref=main";
    };
    f-pkgs = {
      url = "git+file:///home/omen/Documents/Fshix/F-pkgs?ref=v2-agnostic";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.f-bootstrap.follows = "f-bootstrap";
      inputs.perp-src.follows = "perp-src";
      inputs.blake3-c-src.follows = "blake3-c-src";
      inputs.atinout-src.follows = "atinout-src";
    };
    perp-src = {
      url = "http://b0llix.net/perp/distfiles/perp-2.07.tar.gz";
      flake = false;
    };
    blake3-c-src = {
      url = "https://github.com/BLAKE3-team/BLAKE3/archive/df610ddc3b93841ffc59a87e3da659a15910eb46.tar.gz";
      flake = false;
    };
    atinout-src = {
      url = "https://downloads.sourceforge.net/atinout/atinout-0.9.1.tar.gz";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      f-bootstrap,
      f-pkgs,
      perp-src,
      blake3-c-src,
      atinout-src,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forSystems =
        f:
        builtins.listToAttrs (
          map (system: {
            name = system;
            value = f system;
          }) systems
        );

      mkFPkgs =
        system:
        let
          boot = f-bootstrap.packages.${system};
        in
        f-pkgs.lib.mkFPkgs system {
          mkPkgArgs = {
            cc = "${boot.tccCompiler}/bin/tcc";
            ar = "${boot.tccCompiler}/bin/tcc -ar";
            libcInc = "${boot.bootMusl}/include";
            libcLib = "${boot.bootMusl}/lib";
            tccLibDir = boot.tccLibs;
            extraPath = [
              "${boot.tccCompiler}/bin"
            ];
            static = true;
          };
          perpSrc = perp-src;
          blake3Src = blake3-c-src;
          atinoutSrc = atinout-src;
        };

      finixPkgsOverlay = final: _:
        let
          fp = mkFPkgs final.stdenv.hostPlatform.system;
        in
        { } // builtins.listToAttrs (map (k: { name = k; value = fp.${k}; }) (builtins.filter (k: fp ? ${k}) [ "perp" "blake3-c" "atinout" "bootMusl" "cproc" "dash" "qbe" "samurai" "sbase" "tccCompiler" "tccLibs" "ubase" ]));
    in
    {
      nixosModules = import ./modules;
      overlays.decoupling-init = import ./overlays/decoupling-init.nix;
      overlays.finix-pkgs = finixPkgsOverlay;

      lib.finixSystem =
        {
          lib ? null,
          specialArgs ? { },
          modules ? [ ],
          ...
        }:
        let
          resolvedLib = if lib != null then lib else import (nixpkgs + "/lib");
          config = resolvedLib.evalModules {
            class = "nixos";
            specialArgs = resolvedLib.recursiveUpdate { modules = self.nixosModules; } specialArgs;
            modules = [ self.nixosModules.default ] ++ modules;
          };
        in
        config
        // {
          inherit (config._module.args) pkgs;
          lib = resolvedLib;
        };

      packages = forSystems (
        system:
        let
          fp = mkFPkgs system;
          minimal = import ./pkgs/minimal-bootstrap.nix {
            inherit system;
            fPkgs = fp;
          };
        in
        {
          minimal-probe = minimal.staticProbe;
          musl-tcc-probe = minimal.muslTccProbe;
        } // builtins.listToAttrs (map (k: { name = "finix-" + k; value = fp.${k}; }) (builtins.filter (k: fp ? ${k}) [ "perp" "blake3-c" "atinout" "sbase" "ubase" "samurai" "qbe" "cproc" ]))
      );

      devShells = forSystems (
        system:
        let
          fp = mkFPkgs system;
          minimal = import ./pkgs/minimal-bootstrap.nix {
            inherit system;
            fPkgs = fp;
          };
        in
        {
          default = import ./shell.nix {
            inherit system;
            fPkgs = fp;
          };
          minimal = minimal.minimalShell;
        }
      );
    };
}
