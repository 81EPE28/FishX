{
  description = "A collection of overlays, modules, libs, and templates for working with finix";

  outputs =
    { self }:
    let
      sourcesFor = system: import ./nix/tamal { inherit system; };
      sources = sourcesFor "x86_64-linux";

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
        import /home/omen/Documents/Fshix/F-pkgs {
          inherit system;
        };

      finixPkgsOverlay = final: _:
        let
          fp = mkFPkgs final.stdenv.hostPlatform.system;
        in
        {} // builtins.listToAttrs (map (k: { name = k; value = fp.${k}; }) (builtins.filter (k: fp ? ${k}) [ "bootMusl" "cproc" "dash" "qbe" "samurai" "sbase" "tccCompiler" "tccLibs" "ubase" ]));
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
          resolvedLib = if lib != null then lib else import (sources.nixpkgs + "/lib");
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
        } // builtins.listToAttrs (map (k: { name = "finix-" + k; value = fp.${k}; }) (builtins.filter (k: fp ? ${k}) [ "sbase" "ubase" "samurai" "qbe" "cproc" ]))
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
