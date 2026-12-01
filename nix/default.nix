{ nixpkgs }:
let
  lib = nixpkgs.lib;
  packagesFor = import ./packages.nix;
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "x86_64-darwin"
    "aarch64-darwin"
  ];
in
{
  packages = lib.genAttrs systems (system: packagesFor nixpkgs.legacyPackages.${system});

  checks = lib.genAttrs (lib.filter (lib.hasSuffix "-linux") systems) (
    system:
    let
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      gnome-css = pkgs.runCommand "proglang-ufr-gnome-css" {
        nativeBuildInputs = [ pkgs.python3 pkgs.xvfb-run ];
      } ''
        cd ${../.}
        xvfb-run -a python3 scripts/test-gnome-css.py gtk3 ${lib.getLib pkgs.gtk3}/lib/libgtk-3.so.0
        python3 scripts/test-gnome-css.py gtk4 ${lib.getLib pkgs.gtk4}/lib/libgtk-4.so.1
        python3 scripts/test-gnome-css.py shell ${pkgs.gnome-shell}/lib/gnome-shell/libst-*.so
        touch "$out"
      '';
    }
  );

  overlays.default = final: _prev: {
    proglang-ufr-theme = packagesFor final;
  };

  themePaths = import ./theme-paths.nix;

  homeManagerModules = {
    default = ./home-manager;
    ghostty = ./home-manager/ghostty.nix;
    kitty = ./home-manager/kitty.nix;
    zsh = ./home-manager/zsh.nix;
    opencode = ./home-manager/opencode.nix;
    neovim = ./home-manager/neovim.nix;
    gnome = ./home-manager/gnome.nix;
  };
}
