{
  description = "Mirror GitHub repositories to Radicle";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      treefmt = forAllSystems (pkgs: pkgs.treefmt.withConfig ./nix/treefmt.nix);
    in
    {
      nixosModules.default = ./nix/module.nix;

      packages = forAllSystems (pkgs: rec {
        default = pkgs.callPackage ./nix/package.nix { };
        radicle-mirror = default;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.callPackage ./nix/devshell.nix { };
      });

      formatter = treefmt;

      # export every package and devshell as a check so CI builds them all
      checks = forAllSystems (
        pkgs:
        let
          prefixNames = prefix: nixpkgs.lib.mapAttrs' (n: v: nixpkgs.lib.nameValuePair "${prefix}-${n}" v);
        in
        (prefixNames "package" self.packages.${pkgs.stdenv.hostPlatform.system})
        // (prefixNames "devShell" self.devShells.${pkgs.stdenv.hostPlatform.system})
        // {
          formatting = treefmt.${pkgs.stdenv.hostPlatform.system}.check self;
        }
        // nixpkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.isLinux) {
          integration = import ./nix/test.nix { inherit pkgs self; };
        }
      );
    };
}
