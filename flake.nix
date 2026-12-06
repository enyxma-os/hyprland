{
  description = "Enyxma Hyprland pure Lua desktop ecosystem";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in {
      # NixOS sistem modulu
      nixosModules.default = import ./nixos-module.nix;
      nixosModules.hyprland = import ./nixos-module.nix;

      # Home Manager kullanici modulu
      homeManagerModules.default = import ./home-module.nix;
      homeManagerModules.hyprland = import ./home-module.nix;

      # Bagimsiz paket ciktisi
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.callPackage ./default.nix { };
          hyprland = pkgs.callPackage ./default.nix { };
        }
      );

      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShell {
            name = "enyxma-hyprland-dev";
            packages = [
              pkgs.lua
              pkgs.shellcheck
            ];
          };
        }
      );

      checks = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in {
          lua-and-configs = pkgs.runCommand "enyxma-hyprland-checks" {
            nativeBuildInputs = [ pkgs.lua pkgs.bash ];
          } ''
            find ${./.} -name '*.lua' -print0 | xargs -0 -n1 luac -p
            grep -q 'foreground="##' ${./configs/hyprlock.conf}
            grep -q 'globinclude enyxma-theme.conf' ${./configs/kitty.conf}
            touch $out
          '';
        }
      );
    };
}
