{ config, lib, pkgs, ... }:
let
  cfg = config.proglang-ufr-theme.gnome;
  themes = (import ../theme-paths.nix).gnome;
  shellUuid = (builtins.fromJSON (builtins.readFile themes.shellExtension.metadata)).uuid;
  shellDir = "gnome-shell/extensions/${shellUuid}";
  gtk4Imports = ''
    @import url("proglang-ufr-light.css");
    @import url("proglang-ufr-dark.css");
  '';
  homeManagerGtk4 = config.gtk.enable && config.gtk.gtk4.enable;
  homeManagerGtk3 = config.gtk.enable && config.gtk.gtk3.enable;
  iconTheme = "Proglang-UFR";
  gnomePackage = (import ../packages.nix pkgs).gnome;
in
{
  options.proglang-ufr-theme.gnome = {
    enable = lib.mkEnableOption "the ProgLang UFR themes for GNOME";
    light = lib.mkOption {
      type = lib.types.enum [ "unilight" "univerylight" ];
      default = "unilight";
      description = "Light variant for GTK 4 and GNOME Shell.";
    };
    dark = lib.mkOption {
      type = lib.types.enum [ "unidark" "univerydark" ];
      default = "univerydark";
      description = "Dark variant for GTK 4 and GNOME Shell.";
    };
    gtk3.enable = lib.mkEnableOption "installation of the named ProgLang UFR GTK 3 themes";
    gtk4.enable = lib.mkEnableOption "the ProgLang UFR GTK 4 palette";
    gtk4.manageCss = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Add the palette imports to GTK 4's gtk.css. Disable to add the imports yourself.";
    };
    shell.enable = lib.mkEnableOption "installation of the ProgLang UFR Shell extension";
    icons.enable = lib.mkEnableOption "the ProgLang UFR folder icon theme";
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    (lib.mkIf cfg.icons.enable {
      xdg.dataFile."icons/${iconTheme}".source = "${gnomePackage}/share/icons/${iconTheme}";
      gtk.iconTheme = lib.mkIf config.gtk.enable (lib.mkDefault { name = iconTheme; });
      dconf.settings."org/gnome/desktop/interface"."icon-theme" =
        lib.mkIf (!homeManagerGtk3) (lib.mkDefault iconTheme);
    })
    (lib.mkIf cfg.gtk3.enable {
      xdg.dataFile = lib.mapAttrs' (
        variant: source: lib.nameValuePair "themes/proglang-ufr-${variant}" { inherit source; }
      ) themes.gtk3;
    })
    (lib.mkIf cfg.gtk4.enable {
      xdg.configFile = {
        "gtk-4.0/proglang-ufr-light.css".source = themes.gtk4.${cfg.light};
        "gtk-4.0/proglang-ufr-dark.css".source = themes.gtk4.${cfg.dark};
        "gtk-4.0/gtk.css" = lib.mkIf (cfg.gtk4.manageCss && !homeManagerGtk4) {
          text = gtk4Imports;
        };
      };
      gtk.gtk4.extraCss = lib.mkIf (cfg.gtk4.manageCss && homeManagerGtk4) (
        lib.mkBefore gtk4Imports
      );
    })
    (lib.mkIf cfg.shell.enable {
      xdg.dataFile = {
        "${shellDir}/metadata.json".source = themes.shellExtension.metadata;
        "${shellDir}/extension.js".source = themes.shellExtension.entrypoint;
        "${shellDir}/palette-light.css".source = themes.shell.${cfg.light};
        "${shellDir}/palette-dark.css".source = themes.shell.${cfg.dark};
      };
    })
  ]);
}
